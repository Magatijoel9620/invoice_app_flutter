import 'package:flutter/material.dart';

import '../../app/design_tokens.dart';
import '../../services/sync_status.dart';

/// A presentation-only view of the existing sync status and manual sync action.
/// The caller supplies its existing sync callback; this widget never starts,
/// retries, or changes the sync queue itself.
class SyncStatusCard extends StatelessWidget {
  const SyncStatusCard({super.key, required this.status, required this.onSync});

  final SyncStatus status;
  final VoidCallback onSync;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final reducedMotion = MediaQuery.of(context).disableAnimations;
    final isSyncing = status.state == SyncState.syncing;
    final tint = switch (status.state) {
      SyncState.success => colorScheme.primary,
      SyncState.error => colorScheme.error,
      SyncState.offline => colorScheme.onSurfaceVariant,
      SyncState.syncing => colorScheme.primary,
      SyncState.idle => colorScheme.onSurfaceVariant,
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                AnimatedSwitcher(
                  duration: reducedMotion ? Duration.zero : AppMotion.quick,
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: ScaleTransition(scale: animation, child: child),
                  ),
                  child: Icon(
                    _iconFor(status.state),
                    key: ValueKey(status.state),
                    color: tint,
                    size: 26,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _titleFor(status.state),
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      AnimatedSwitcher(
                        duration: reducedMotion
                            ? Duration.zero
                            : AppMotion.quick,
                        child: Text(
                          _summaryFor(status),
                          key: ValueKey<String>(
                            '${status.state}:${status.pending}:${status.failed}:${status.lastSyncedAt}',
                          ),
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                IconButton.filledTonal(
                  tooltip: isSyncing ? 'Sync in progress' : 'Sync now',
                  onPressed: isSyncing ? null : onSync,
                  icon: Icon(
                    isSyncing
                        ? Icons.hourglass_top_rounded
                        : Icons.sync_rounded,
                  ),
                ),
              ],
            ),
            if (isSyncing && !reducedMotion) ...[
              const SizedBox(height: AppSpacing.sm),
              const LinearProgressIndicator(),
            ],
            if (status.lastSyncedAt != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Divider(color: colorScheme.outlineVariant),
              Row(
                children: [
                  Icon(
                    Icons.schedule_rounded,
                    size: 16,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      'Last synced ${_formatLastSync(context, status.lastSyncedAt!)}',
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  static IconData _iconFor(SyncState state) => switch (state) {
    SyncState.syncing => Icons.sync_rounded,
    SyncState.success => Icons.cloud_done_outlined,
    SyncState.error => Icons.cloud_off_outlined,
    SyncState.idle => Icons.cloud_outlined,
    SyncState.offline => Icons.cloud_off_outlined,
  };

  static String _titleFor(SyncState state) => switch (state) {
    SyncState.syncing => 'Syncing…',
    SyncState.success => 'Cloud synced',
    SyncState.error => 'Sync needs attention',
    SyncState.idle => 'Ready to sync',
    SyncState.offline => 'Cloud offline',
  };

  static String _summaryFor(SyncStatus status) {
    if (status.state == SyncState.syncing) {
      return status.pending == 0
          ? 'Your latest changes are being synchronized.'
          : 'Syncing ${status.pending} pending change${status.pending == 1 ? '' : 's'}.';
    }
    if (status.state == SyncState.offline) {
      if (status.failed > 0) {
        return '${status.pending} change${status.pending == 1 ? '' : 's'} remain on this device · ${status.failed} need attention. Local data remains available offline.';
      }
      return status.pending == 0
          ? 'Your data remains available on this device while offline.'
          : '${status.pending} change${status.pending == 1 ? '' : 's'} remain safely on this device.';
    }
    if (status.failed > 0) {
      return '${status.pending} change${status.pending == 1 ? '' : 's'} pending · ${status.failed} need attention. Local data is safe.';
    }
    if (status.pending > 0) {
      return '${status.pending} change${status.pending == 1 ? '' : 's'} waiting to sync. Local data is safe.';
    }
    if (status.state == SyncState.error) {
      return 'The last sync did not complete. Your local data is safe.';
    }
    return 'No pending local changes.';
  }

  static String _formatLastSync(BuildContext context, DateTime value) {
    final local = value.toLocal();
    final date = MaterialLocalizations.of(context).formatMediumDate(local);
    final time = MaterialLocalizations.of(
      context,
    ).formatTimeOfDay(TimeOfDay.fromDateTime(local));
    return '$date at $time';
  }
}
