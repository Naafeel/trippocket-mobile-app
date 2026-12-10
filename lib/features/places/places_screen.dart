import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:trippocket/core/widgets/content_card.dart';
import 'package:trippocket/core/widgets/empty_state_widget.dart';
import 'package:trippocket/core/widgets/loading_indicator.dart';
import 'package:trippocket/core/widgets/section_heading.dart';
import 'package:trippocket/core/widgets/sync_status_indicator.dart';
import 'package:trippocket/features/places/widgets/place_form_sheet.dart';
import 'package:trippocket/models/saved_place.dart';
import 'package:trippocket/providers/saved_places_provider.dart';

/// Functional Saved Places screen with search, category filters, and CRUD.
class PlacesScreen extends StatelessWidget {
  const PlacesScreen({super.key});

  void _openForm(BuildContext context, {SavedPlace? existingPlace}) {
    final provider = context.read<SavedPlacesProvider>();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => ChangeNotifierProvider<SavedPlacesProvider>.value(
        value: provider,
        child: PlaceFormSheet(existingPlace: existingPlace),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, SavedPlace place) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Place'),
        content: Text('Remove "${place.name}" from saved places?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              'Delete',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await context.read<SavedPlacesProvider>().deletePlace(place.id);
    }
  }

  IconData _categoryIcon(String category) {
    switch (category) {
      case 'Attraction':
        return Icons.attractions_outlined;
      case 'Accommodation':
        return Icons.hotel_outlined;
      case 'Food and Dining':
        return Icons.restaurant_outlined;
      case 'Nature':
        return Icons.park_outlined;
      case 'Historical Site':
        return Icons.account_balance_outlined;
      case 'Shopping':
        return Icons.shopping_bag_outlined;
      default:
        return Icons.place_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SavedPlacesProvider>();

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: SectionHeading(
                    title: 'Saved Places',
                    subtitle:
                        'Keep track of destinations and points of interest.',
                  ),
                ),
                SyncStatusIndicator(status: provider.syncStatus),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              onChanged: provider.setSearchQuery,
              decoration: const InputDecoration(
                hintText: 'Search by name or location',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: const Text('All'),
                      selected: provider.selectedCategory == null,
                      onSelected: (_) => provider.setSelectedCategory(null),
                    ),
                  ),
                  ...SavedPlace.categories.map(
                    (category) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(category),
                        selected: provider.selectedCategory == category,
                        onSelected: (_) => provider.setSelectedCategory(
                          provider.selectedCategory == category
                              ? null
                              : category,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (provider.errorMessage != null) ...[
              const SizedBox(height: 8),
              MaterialBanner(
                content: Text(provider.errorMessage!),
                actions: [
                  TextButton(
                    onPressed: provider.clearError,
                    child: const Text('Dismiss'),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            Expanded(child: _buildBody(context, provider)),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Place'),
      ),
    );
  }

  Widget _buildBody(BuildContext context, SavedPlacesProvider provider) {
    if (provider.isLoading) {
      return const LoadingIndicator(label: 'Loading saved places...');
    }

    if (provider.places.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.place_outlined,
        title: 'No saved places yet',
        message: 'Tap Add Place to bookmark destinations and attractions.',
      );
    }

    final filtered = provider.filteredPlaces;
    if (filtered.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.search_off_outlined,
        title: 'No matching places',
        message: 'Try adjusting your search or category filter.',
      );
    }

    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 88),
      itemCount: filtered.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final place = filtered[index];
        return ContentCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: colorScheme.secondary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      _categoryIcon(place.category),
                      color: colorScheme.secondary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          place.name,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          place.location,
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      place.isVisited
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      color: place.isVisited
                          ? colorScheme.secondary
                          : colorScheme.onSurfaceVariant,
                    ),
                    tooltip: place.isVisited
                        ? 'Mark as not visited'
                        : 'Mark as visited',
                    onPressed: () => provider.toggleVisited(place),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Chip(
                    label: Text(place.category, style: textTheme.labelSmall),
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                  ),
                  Chip(
                    label: Text(
                      place.isVisited ? 'Visited' : 'Want to visit',
                      style: textTheme.labelSmall,
                    ),
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                  ),
                  if (place.hasPendingWrites)
                    Text(
                      'Pending sync',
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.secondary,
                      ),
                    ),
                ],
              ),
              if (place.notes.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  place.notes,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton.icon(
                    onPressed: () => _openForm(context, existingPlace: place),
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    label: const Text('Edit'),
                  ),
                  TextButton.icon(
                    onPressed: () => _confirmDelete(context, place),
                    icon: Icon(
                      Icons.delete_outline,
                      size: 16,
                      color: colorScheme.error,
                    ),
                    label: Text(
                      'Delete',
                      style: TextStyle(color: colorScheme.error),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
