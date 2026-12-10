import 'package:flutter/material.dart';

import 'package:trippocket/core/widgets/content_card.dart';
import 'package:trippocket/models/itinerary_item.dart';

/// Custom timeline widget grouping itinerary activities by date.
class ItineraryTimeline extends StatelessWidget {
  const ItineraryTimeline({
    super.key,
    required this.items,
    required this.onToggleComplete,
    required this.onEdit,
    required this.onDelete,
  });

  final List<ItineraryItem> items;
  final ValueChanged<ItineraryItem> onToggleComplete;
  final ValueChanged<ItineraryItem> onEdit;
  final ValueChanged<ItineraryItem> onDelete;

  @override
  Widget build(BuildContext context) {
    final grouped = <DateTime, List<ItineraryItem>>{};
    for (final item in items) {
      final dateKey = DateTime(
        item.scheduledAt.year,
        item.scheduledAt.month,
        item.scheduledAt.day,
      );
      grouped.putIfAbsent(dateKey, () => []).add(item);
    }

    final dates = grouped.keys.toList()..sort();

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 88),
      itemCount: dates.length,
      itemBuilder: (context, index) {
        final date = dates[index];
        final dayItems = grouped[date]!;
        return _TimelineDayGroup(
          date: date,
          items: dayItems,
          onToggleComplete: onToggleComplete,
          onEdit: onEdit,
          onDelete: onDelete,
        );
      },
    );
  }
}

class _TimelineDayGroup extends StatelessWidget {
  const _TimelineDayGroup({
    required this.date,
    required this.items,
    required this.onToggleComplete,
    required this.onEdit,
    required this.onDelete,
  });

  final DateTime date;
  final List<ItineraryItem> items;
  final ValueChanged<ItineraryItem> onToggleComplete;
  final ValueChanged<ItineraryItem> onEdit;
  final ValueChanged<ItineraryItem> onDelete;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final dateLabel = MaterialLocalizations.of(context).formatMediumDate(date);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  size: 16,
                  color: colorScheme.secondary,
                ),
                const SizedBox(width: 8),
                Text(
                  dateLabel,
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
          ...List.generate(items.length, (i) {
            final item = items[i];
            final isLast = i == items.length - 1;
            return _TimelineActivityRow(
              item: item,
              isLast: isLast,
              onToggleComplete: () => onToggleComplete(item),
              onEdit: () => onEdit(item),
              onDelete: () => onDelete(item),
            );
          }),
        ],
      ),
    );
  }
}

class _TimelineActivityRow extends StatelessWidget {
  const _TimelineActivityRow({
    required this.item,
    required this.isLast,
    required this.onToggleComplete,
    required this.onEdit,
    required this.onDelete,
  });

  final ItineraryItem item;
  final bool isLast;
  final VoidCallback onToggleComplete;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final timeLabel = MaterialLocalizations.of(context)
        .formatTimeOfDay(TimeOfDay.fromDateTime(item.scheduledAt));

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                Container(
                  width: 14,
                  height: 14,
                  margin: const EdgeInsets.only(top: 16),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: item.isCompleted
                        ? colorScheme.secondary
                        : Colors.white,
                    border: Border.all(
                      color: item.isCompleted
                          ? colorScheme.secondary
                          : colorScheme.primary,
                      width: 2,
                    ),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: colorScheme.primary.withValues(alpha: 0.2),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ContentCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.title,
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              decoration: item.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            item.isCompleted
                                ? Icons.check_circle
                                : Icons.radio_button_unchecked,
                            color: item.isCompleted
                                ? colorScheme.secondary
                                : colorScheme.onSurfaceVariant,
                          ),
                          tooltip: item.isCompleted
                              ? 'Mark incomplete'
                              : 'Mark complete',
                          onPressed: onToggleComplete,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.access_time,
                              size: 14,
                              color: colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Text(timeLabel, style: textTheme.bodySmall),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.place_outlined,
                              size: 14,
                              color: colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Text(item.location, style: textTheme.bodySmall),
                          ],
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
                          label: Text(
                            item.category,
                            style: textTheme.labelSmall,
                          ),
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                        ),
                        if (item.hasPendingWrites)
                          Text(
                            'Pending sync',
                            style: textTheme.labelSmall?.copyWith(
                              color: colorScheme.secondary,
                            ),
                          ),
                      ],
                    ),
                    if (item.notes.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        item.notes,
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
                          onPressed: onEdit,
                          icon: const Icon(Icons.edit_outlined, size: 16),
                          label: const Text('Edit'),
                        ),
                        TextButton.icon(
                          onPressed: onDelete,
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
              ),
            ),
          ),
        ],
      ),
    );
  }
}
