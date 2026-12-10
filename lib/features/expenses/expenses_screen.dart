import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:trippocket/core/widgets/content_card.dart';
import 'package:trippocket/core/widgets/empty_state_widget.dart';
import 'package:trippocket/core/widgets/loading_indicator.dart';
import 'package:trippocket/core/widgets/section_heading.dart';
import 'package:trippocket/core/widgets/sync_status_indicator.dart';
import 'package:trippocket/features/expenses/widgets/expense_form_sheet.dart';
import 'package:trippocket/features/expenses/widgets/spending_breakdown.dart';
import 'package:trippocket/models/travel_expense.dart';
import 'package:trippocket/providers/expense_provider.dart';

/// Functional Travel Expenses screen with LKR summaries, breakdown, and CRUD.
class ExpensesScreen extends StatelessWidget {
  const ExpensesScreen({super.key});

  void _openForm(BuildContext context, {TravelExpense? existingExpense}) {
    final provider = context.read<ExpenseProvider>();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => ChangeNotifierProvider<ExpenseProvider>.value(
        value: provider,
        child: ExpenseFormSheet(existingExpense: existingExpense),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    TravelExpense expense,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Expense'),
        content: Text('Remove "${expense.title}" from your expenses?'),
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
      await context.read<ExpenseProvider>().deleteExpense(expense.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExpenseProvider>();

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
        children: [
          Row(
            children: [
              const Expanded(
                child: SectionHeading(
                  title: 'Travel Expenses',
                  subtitle: 'Monitor your trip spending in LKR.',
                ),
              ),
              SyncStatusIndicator(status: provider.syncStatus),
            ],
          ),
          const SizedBox(height: 12),
          _SummaryCard(provider: provider),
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
          if (!provider.isLoading && provider.expenses.isNotEmpty) ...[
            const SizedBox(height: 12),
            SpendingBreakdown(
              totalMinor: provider.totalMinor,
              categoryTotalsMinor: provider.categoryTotalsMinor,
            ),
            const SizedBox(height: 12),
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
                  ...TravelExpense.categories.map(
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
          ],
          const SizedBox(height: 12),
          ..._buildExpenseList(context, provider),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Expense'),
      ),
    );
  }

  List<Widget> _buildExpenseList(
    BuildContext context,
    ExpenseProvider provider,
  ) {
    if (provider.isLoading) {
      return const [
        SizedBox(height: 48),
        LoadingIndicator(label: 'Loading expenses...'),
      ];
    }

    if (provider.expenses.isEmpty) {
      return const [
        SizedBox(height: 24),
        EmptyStateWidget(
          icon: Icons.account_balance_wallet_outlined,
          title: 'No expenses recorded yet',
          message: 'Tap Add Expense to log your travel spending in LKR.',
        ),
      ];
    }

    final filtered = provider.filteredExpenses;
    if (filtered.isEmpty) {
      return const [
        SizedBox(height: 24),
        EmptyStateWidget(
          icon: Icons.filter_list_off_outlined,
          title: 'No matching expenses',
          message: 'Try selecting a different category filter.',
        ),
      ];
    }

    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final localizations = MaterialLocalizations.of(context);

    return filtered.map((expense) {
      return Padding(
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
                      expense.title,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    TravelExpense.formatLkr(expense.amountMinor),
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${localizations.formatMediumDate(expense.expenseDate)} • ${expense.paymentMethod}',
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Chip(
                    label: Text(expense.category, style: textTheme.labelSmall),
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                  ),
                  if (expense.hasPendingWrites)
                    Text(
                      'Pending sync',
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.secondary,
                      ),
                    ),
                ],
              ),
              if (expense.notes.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  expense.notes,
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
                    onPressed: () =>
                        _openForm(context, existingExpense: expense),
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    label: const Text('Edit'),
                  ),
                  TextButton.icon(
                    onPressed: () => _confirmDelete(context, expense),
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
      );
    }).toList();
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.provider});

  final ExpenseProvider provider;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return ContentCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Total Spent', style: textTheme.labelMedium),
                const SizedBox(height: 4),
                Text(
                  TravelExpense.formatLkr(provider.totalMinor),
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'Today: ${TravelExpense.formatLkr(provider.todayMinor)}',
                style: textTheme.bodySmall,
              ),
              const SizedBox(height: 4),
              Text(
                '${provider.expenseCount} expenses',
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
