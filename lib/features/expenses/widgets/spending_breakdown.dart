import 'package:flutter/material.dart';

import 'package:trippocket/core/widgets/content_card.dart';
import 'package:trippocket/models/travel_expense.dart';

/// Custom widget displaying proportional category spending bars in LKR.
class SpendingBreakdown extends StatelessWidget {
  const SpendingBreakdown({
    super.key,
    required this.totalMinor,
    required this.categoryTotalsMinor,
  });

  final int totalMinor;
  final Map<String, int> categoryTotalsMinor;

  @override
  Widget build(BuildContext context) {
    if (totalMinor <= 0 || categoryTotalsMinor.isEmpty) {
      return const SizedBox.shrink();
    }

    final sortedEntries = categoryTotalsMinor.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ContentCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Spending Breakdown',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          ...sortedEntries.map((entry) {
            final ratio = totalMinor > 0 ? entry.value / totalMinor : 0.0;
            final percent = (ratio * 100).round();
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${entry.key} ($percent%)',
                          style: textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Text(
                        TravelExpense.formatLkr(entry.value),
                        style: textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: ratio.clamp(0.0, 1.0),
                      minHeight: 8,
                      backgroundColor: colorScheme.primary.withValues(
                        alpha: 0.1,
                      ),
                      color: colorScheme.secondary,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
