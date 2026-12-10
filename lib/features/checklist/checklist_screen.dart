import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:trippocket/core/widgets/content_card.dart';
import 'package:trippocket/core/widgets/empty_state_widget.dart';
import 'package:trippocket/core/widgets/loading_indicator.dart';
import 'package:trippocket/core/widgets/section_heading.dart';
import 'package:trippocket/core/widgets/sync_status_indicator.dart';
import 'package:trippocket/features/checklist/widgets/checklist_form_sheet.dart';
import 'package:trippocket/features/checklist/widgets/travel_readiness_indicator.dart';
import 'package:trippocket/models/checklist_item.dart';
import 'package:trippocket/providers/checklist_provider.dart';

/// Functional Travel Checklist screen with readiness indicator and CRUD.
class ChecklistScreen extends StatelessWidget {
  const ChecklistScreen({super.key});

  void _openForm(BuildContext context, {ChecklistItem? existingItem}) {
    final provider = context.read<ChecklistProvider>();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => ChangeNotifierProvider<ChecklistProvider>.value(
        value: provider,
        child: ChecklistFormSheet(existingItem: existingItem),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, ChecklistItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Item'),
        content: Text('Remove "${item.title}" from your checklist?'),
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
      await context.read<ChecklistProvider>().deleteItem(item.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ChecklistProvider>();

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
        children: [
          Row(
            children: [
              const Expanded(
                child: SectionHeading(
                  title: 'Travel Checklist',
                  subtitle: 'Prepare essentials and pre-departure tasks.',
                ),
              ),
              SyncStatusIndicator(status: provider.syncStatus),
            ],
          ),
          const SizedBox(height: 12),
          TravelReadinessIndicator(
            percentage: provider.completionPercentage,
            completedCount: provider.completedCount,
            totalCount: provider.totalCount,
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
          if (!provider.isLoading && provider.items.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: Text('All (${provider.totalCount})'),
                  selected: provider.filter == ChecklistFilter.all,
                  onSelected: (_) => provider.setFilter(ChecklistFilter.all),
                ),
                ChoiceChip(
                  label: Text('Pending (${provider.pendingCount})'),
                  selected: provider.filter == ChecklistFilter.pending,
                  onSelected: (_) =>
                      provider.setFilter(ChecklistFilter.pending),
                ),
                ChoiceChip(
                  label: Text('Completed (${provider.completedCount})'),
                  selected: provider.filter == ChecklistFilter.completed,
                  onSelected: (_) =>
                      provider.setFilter(ChecklistFilter.completed),
                ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          ..._buildChecklistGroups(context, provider),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Item'),
      ),
    );
  }

  List<Widget> _buildChecklistGroups(
    BuildContext context,
    ChecklistProvider provider,
  ) {
    if (provider.isLoading) {
      return const [
        SizedBox(height: 48),
        LoadingIndicator(label: 'Loading checklist...'),
      ];
    }

    if (provider.items.isEmpty) {
      return const [
        SizedBox(height: 24),
        EmptyStateWidget(
          icon: Icons.checklist_outlined,
          title: 'No checklist items yet',
          message: 'Tap Add Item to list packing essentials and tasks.',
        ),
      ];
    }

    final grouped = provider.groupedFilteredItems;
    if (grouped.isEmpty) {
      return const [
        SizedBox(height: 24),
        EmptyStateWidget(
          icon: Icons.filter_list_off_outlined,
          title: 'No items match this filter',
          message: 'Try switching between All, Pending, or Completed.',
        ),
      ];
    }

    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return grouped.entries.map((entry) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              entry.key,
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            ContentCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: entry.value.map((item) {
                  return CheckboxListTile(
                    value: item.isCompleted,
                    onChanged: (_) => provider.toggleComplete(item),
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(
                      item.title,
                      style: TextStyle(
                        decoration: item.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (item.notes.isNotEmpty) Text(item.notes),
                        if (item.hasPendingWrites)
                          Text(
                            'Pending sync',
                            style: textTheme.labelSmall?.copyWith(
                              color: colorScheme.secondary,
                            ),
                          ),
                      ],
                    ),
                    secondary: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit_outlined, size: 20),
                          tooltip: 'Edit',
                          onPressed: () =>
                              _openForm(context, existingItem: item),
                        ),
                        IconButton(
                          icon: Icon(
                            Icons.delete_outline,
                            size: 20,
                            color: colorScheme.error,
                          ),
                          tooltip: 'Delete',
                          onPressed: () => _confirmDelete(context, item),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      );
    }).toList();
  }
}
