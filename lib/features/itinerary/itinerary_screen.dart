import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:trippocket/core/widgets/empty_state_widget.dart';
import 'package:trippocket/core/widgets/loading_indicator.dart';
import 'package:trippocket/core/widgets/section_heading.dart';
import 'package:trippocket/core/widgets/sync_status_indicator.dart';
import 'package:trippocket/features/itinerary/widgets/itinerary_form_sheet.dart';
import 'package:trippocket/features/itinerary/widgets/itinerary_timeline.dart';
import 'package:trippocket/models/itinerary_item.dart';
import 'package:trippocket/providers/itinerary_provider.dart';

/// Functional Itinerary Planner screen with timeline and CRUD actions.
class ItineraryScreen extends StatelessWidget {
  const ItineraryScreen({super.key});

  void _openForm(BuildContext context, {ItineraryItem? existingItem}) {
    final provider = context.read<ItineraryProvider>();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => ChangeNotifierProvider<ItineraryProvider>.value(
        value: provider,
        child: ItineraryFormSheet(existingItem: existingItem),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, ItineraryItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Activity'),
        content: Text('Remove "${item.title}" from your itinerary?'),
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
      await context.read<ItineraryProvider>().deleteItem(item.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ItineraryProvider>();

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
                    title: 'Itinerary Planner',
                    subtitle: 'Organize your day-by-day travel schedule.',
                  ),
                ),
                SyncStatusIndicator(status: provider.syncStatus),
              ],
            ),
            if (provider.errorMessage != null) ...[
              const SizedBox(height: 12),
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
        label: const Text('Add Activity'),
      ),
    );
  }

  Widget _buildBody(BuildContext context, ItineraryProvider provider) {
    if (provider.isLoading) {
      return const LoadingIndicator(label: 'Loading itinerary...');
    }

    if (provider.items.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.event_note_outlined,
        title: 'No itinerary items yet',
        message: 'Tap Add Activity to schedule your flights, stays, and sightseeing.',
      );
    }

    return ItineraryTimeline(
      items: provider.items,
      onToggleComplete: provider.toggleComplete,
      onEdit: (item) => _openForm(context, existingItem: item),
      onDelete: (item) => _confirmDelete(context, item),
    );
  }
}
