import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:trippocket/core/sync/sync_state.dart';
import 'package:trippocket/core/theme/app_theme.dart';
import 'package:trippocket/core/widgets/sync_status_indicator.dart';

void main() {
  group('resolveSyncStatus', () {
    test('prioritizes error, loading, pending, cached, then synced', () {
      expect(
        resolveSyncStatus(
          isLoading: true,
          errorMessage: 'Error',
          pendingMutations: 1,
          hasPendingWrites: true,
          isFromCache: true,
        ),
        SyncStatus.error,
      );
      expect(
        resolveSyncStatus(
          isLoading: true,
          errorMessage: null,
          pendingMutations: 1,
          hasPendingWrites: false,
          isFromCache: true,
        ),
        SyncStatus.loading,
      );
      expect(
        resolveSyncStatus(
          isLoading: false,
          errorMessage: null,
          pendingMutations: 1,
          hasPendingWrites: false,
          isFromCache: true,
        ),
        SyncStatus.pending,
      );
      expect(
        resolveSyncStatus(
          isLoading: false,
          errorMessage: null,
          pendingMutations: 0,
          hasPendingWrites: false,
          isFromCache: true,
        ),
        SyncStatus.cached,
      );
      expect(
        resolveSyncStatus(
          isLoading: false,
          errorMessage: null,
          pendingMutations: 0,
          hasPendingWrites: false,
          isFromCache: false,
        ),
        SyncStatus.synced,
      );
    });
  });

  testWidgets('SyncStatusIndicator renders all five states', (
    WidgetTester tester,
  ) async {
    for (final entry in {
      SyncStatus.loading: 'Loading...',
      SyncStatus.cached: 'Cached',
      SyncStatus.pending: 'Pending sync',
      SyncStatus.synced: 'Synced',
      SyncStatus.error: 'Sync error',
    }.entries) {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(body: SyncStatusIndicator(status: entry.key)),
        ),
      );
      expect(find.text(entry.value), findsOneWidget);
    }
  });
}
