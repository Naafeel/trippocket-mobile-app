import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:trippocket/core/sync/sync_state.dart';
import 'package:trippocket/core/widgets/content_card.dart';
import 'package:trippocket/core/widgets/section_heading.dart';
import 'package:trippocket/core/widgets/sync_status_indicator.dart';
import 'package:trippocket/features/dashboard/widgets/dashboard_summary_card.dart';
import 'package:trippocket/models/travel_expense.dart';
import 'package:trippocket/providers/auth_provider.dart';
import 'package:trippocket/providers/checklist_provider.dart';
import 'package:trippocket/providers/expense_provider.dart';
import 'package:trippocket/providers/itinerary_provider.dart';
import 'package:trippocket/providers/saved_places_provider.dart';

/// Travel overview dashboard for TripPocket.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.onNavigateToTab});

  final ValueChanged<int> onNavigateToTab;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final itinerary = context.watch<ItineraryProvider>();
    final places = context.watch<SavedPlacesProvider>();
    final expenses = context.watch<ExpenseProvider>();
    final checklist = context.watch<ChecklistProvider>();
    final email = auth.user?.email;
    final greetingName = (email != null && email.contains('@'))
        ? email.split('@').first
        : 'Traveler';
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final nextItem = itinerary.nextUpcomingItem;
    final itinerarySummary = itinerary.isLoading
        ? 'Loading itinerary...'
        : itinerary.items.isEmpty
        ? 'No itinerary items yet'
        : '${itinerary.upcomingCount} upcoming • ${itinerary.completedCount} completed'
              '${nextItem != null ? '\nNext: ${nextItem.title}' : ''}';
    final placesSummary = places.isLoading
        ? 'Loading saved places...'
        : places.places.isEmpty
        ? 'No saved places yet'
        : '${places.totalCount} saved • ${places.visitedCount} visited • ${places.unvisitedCount} to visit';
    final expenseSummary = expenses.isLoading
        ? 'Loading expenses...'
        : expenses.expenses.isEmpty
        ? 'LKR 0.00 — No expenses recorded'
        : '${TravelExpense.formatLkr(expenses.totalMinor)} • ${expenses.expenseCount} expenses\nToday: ${TravelExpense.formatLkr(expenses.todayMinor)}';
    final checklistSummary = checklist.isLoading
        ? 'Loading checklist...'
        : checklist.items.isEmpty
        ? '0 / 0 items — No checklist items yet'
        : '${checklist.completedCount} / ${checklist.totalCount} packed (${checklist.completionPercentage}%)';

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ContentCard(
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: colorScheme.primary,
                foregroundColor: Colors.white,
                child: const Icon(Icons.luggage_outlined),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome, $greetingName',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (email != null)
                      Text(
                        email,
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: () => context.read<AuthProvider>().signOut(),
                icon: const Icon(Icons.logout, size: 18),
                label: const Text('Sign Out'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            const Expanded(
              child: SectionHeading(
                title: 'Dashboard',
                subtitle: 'Overview of your travel planning modules.',
              ),
            ),
            SyncStatusIndicator(
              status: _aggregateSyncStatus([
                itinerary.syncStatus,
                places.syncStatus,
                expenses.syncStatus,
                checklist.syncStatus,
              ]),
            ),
          ],
        ),
        const SizedBox(height: 12),
        DashboardSummaryCard(
          icon: Icons.calendar_today_outlined,
          title: 'Upcoming Itinerary',
          summary: itinerarySummary,
          onTap: () => onNavigateToTab(1),
        ),
        const SizedBox(height: 12),
        DashboardSummaryCard(
          icon: Icons.place_outlined,
          title: 'Saved Places',
          summary: placesSummary,
          onTap: () => onNavigateToTab(2),
        ),
        const SizedBox(height: 12),
        DashboardSummaryCard(
          icon: Icons.account_balance_wallet_outlined,
          title: 'Travel Expenses (LKR)',
          summary: expenseSummary,
          onTap: () => onNavigateToTab(3),
        ),
        const SizedBox(height: 12),
        DashboardSummaryCard(
          icon: Icons.checklist_outlined,
          title: 'Packing Checklist',
          summary: checklistSummary,
          onTap: () => onNavigateToTab(4),
        ),
        const SizedBox(height: 20),
        const SectionHeading(title: 'Quick Actions'),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ActionChip(
              avatar: const Icon(Icons.event_note_outlined, size: 18),
              label: const Text('Plan Itinerary'),
              onPressed: () => onNavigateToTab(1),
            ),
            ActionChip(
              avatar: const Icon(Icons.place_outlined, size: 18),
              label: const Text('Browse Places'),
              onPressed: () => onNavigateToTab(2),
            ),
            ActionChip(
              avatar: const Icon(
                Icons.account_balance_wallet_outlined,
                size: 18,
              ),
              label: const Text('Log Expense'),
              onPressed: () => onNavigateToTab(3),
            ),
            ActionChip(
              avatar: const Icon(Icons.checklist_outlined, size: 18),
              label: const Text('Open Checklist'),
              onPressed: () => onNavigateToTab(4),
            ),
          ],
        ),
      ],
    );
  }

  SyncStatus _aggregateSyncStatus(List<SyncStatus> statuses) {
    if (statuses.contains(SyncStatus.error)) return SyncStatus.error;
    if (statuses.contains(SyncStatus.loading)) return SyncStatus.loading;
    if (statuses.contains(SyncStatus.pending)) return SyncStatus.pending;
    if (statuses.contains(SyncStatus.cached)) return SyncStatus.cached;
    return SyncStatus.synced;
  }
}
