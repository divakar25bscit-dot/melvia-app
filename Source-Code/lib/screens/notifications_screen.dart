import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/app_state_provider.dart';
import '../themes/app_colors.dart';
import '../themes/app_spacing.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  Future<void> _confirmClear(
    BuildContext context,
    AppStateProvider appState,
  ) async {
    final clear = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear notifications?'),
        content: const Text(
          'This will remove all notifications from the list.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Clear all'),
          ),
        ],
      ),
    );
    if (clear == true) appState.clearNotifications();
  }

  String _formatTimestamp(BuildContext context, DateTime timestamp) {
    final now = DateTime.now();
    final age = now.difference(timestamp);
    if (age < const Duration(minutes: 1)) return 'Just now';
    if (age < const Duration(hours: 1)) {
      return '${age.inMinutes} min ago';
    }
    if (age < const Duration(days: 1)) return '${age.inHours} hr ago';

    final time = MaterialLocalizations.of(context)
        .formatTimeOfDay(TimeOfDay.fromDateTime(timestamp));
    final sameDate =
        now.year == timestamp.year &&
        now.month == timestamp.month &&
        now.day == timestamp.day;
    final yesterday = now.subtract(const Duration(days: 1));
    final isYesterday =
        yesterday.year == timestamp.year &&
        yesterday.month == timestamp.month &&
        yesterday.day == timestamp.day;
    if (sameDate) return 'Today at $time';
    if (isYesterday) return 'Yesterday at $time';
    final date = MaterialLocalizations.of(context).formatMediumDate(timestamp);
    return '$date at $time';
  }

  @override
  Widget build(BuildContext context) {
    final notifications = context.select(
      (AppStateProvider state) => state.notifications,
    );
    final unreadCount = context.select(
      (AppStateProvider state) => state.unreadCount,
    );
    final appState = context.read<AppStateProvider>();
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (unreadCount > 0)
            TextButton(
              onPressed: appState.markAllRead,
              child: const Text('Mark all read'),
            ),
          if (notifications.isNotEmpty)
            IconButton(
              tooltip: 'Clear notifications',
              onPressed: () => _confirmClear(context, appState),
              icon: const Icon(Icons.delete_sweep_outlined),
            ),
        ],
      ),
      body: notifications.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xxl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.notifications_none_rounded,
                      size: 56,
                      color: colorScheme.outline,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text("You're all caught up", style: textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'New notifications will appear here.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          : ListView.separated(
              padding: AppSpacing.screenPadding,
              itemCount: notifications.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                final item = notifications[index];
                return Card(
                  color: item.isRead
                      ? colorScheme.surface
                      : AppColors.primary.withValues(alpha: 0.05),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                    onTap: () => appState.markNotificationRead(item.id),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: item.accentColor.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusMd,
                              ),
                            ),
                            child: Icon(item.icon, color: item.accentColor),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        item.title,
                                        style: textTheme.titleSmall,
                                      ),
                                    ),
                                    if (!item.isRead)
                                      Semantics(
                                        label: 'Unread',
                                        child: Container(
                                          width: 8,
                                          height: 8,
                                          decoration: const BoxDecoration(
                                            color: AppColors.primary,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.xxs),
                                Text(
                                  item.message,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  _formatTimestamp(context, item.createdAt),
                                  style: textTheme.labelSmall?.copyWith(
                                    color: colorScheme.outline,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
