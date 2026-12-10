import 'package:flutter/material.dart';

import 'package:trippocket/core/sync/sync_state.dart';

/// Displays a compact, accessible synchronization status badge.
class SyncStatusIndicator extends StatelessWidget {
  const SyncStatusIndicator({super.key, required this.status});

  final SyncStatus status;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final (IconData icon, String label, Color color) = switch (status) {
      SyncStatus.loading => (
        Icons.sync,
        'Loading...',
        colorScheme.onSurfaceVariant,
      ),
      SyncStatus.cached => (
        Icons.offline_pin_outlined,
        'Cached',
        colorScheme.primary,
      ),
      SyncStatus.pending => (
        Icons.cloud_upload_outlined,
        'Pending sync',
        colorScheme.secondary,
      ),
      SyncStatus.synced => (
        Icons.cloud_done_outlined,
        'Synced',
        colorScheme.secondary,
      ),
      SyncStatus.error => (
        Icons.error_outline,
        'Sync error',
        colorScheme.error,
      ),
    };

    return Semantics(
      label: 'Synchronization status: $label',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              style: textTheme.labelSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
