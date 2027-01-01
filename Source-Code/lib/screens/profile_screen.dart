import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/app_activity.dart';
import '../providers/app_state_provider.dart';
import '../providers/auth_provider.dart';
import '../themes/app_colors.dart';
import '../themes/app_spacing.dart';
import 'login_screen.dart';
import 'profile_edit_screen.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  String _initialsFor(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'M';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  String _memberSince(BuildContext context, DateTime date) {
    return MaterialLocalizations.of(context).formatMediumDate(date);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.select((AuthProvider auth) => auth.currentUser);
    final (favoriteItems, unreadCount, activities) = context.select(
      (AppStateProvider state) =>
          (state.favoriteItems, state.unreadCount, state.activityHistory),
    );
    final auth = context.read<AuthProvider>();
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          Card(
            child: Padding(
              padding: AppSpacing.cardPadding,
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 42,
                    backgroundColor: AppColors.primary,
                    backgroundImage: user?.photoBytes == null
                        ? null
                        : MemoryImage(user!.photoBytes!),
                    child: user?.photoBytes == null
                        ? Text(
                            _initialsFor(user?.name ?? 'Melvia Guest'),
                            style: textTheme.headlineMedium?.copyWith(
                              color: Colors.white,
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(user?.name ?? 'Guest', style: textTheme.titleLarge),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    user?.email ?? 'Sign in to manage your profile',
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (user != null) ...[
                    const SizedBox(height: AppSpacing.lg),
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<bool>(
                            builder: (_) => ProfileEditScreen(
                              initialName: user.name,
                              initialEmail: user.email,
                              initialPhotoBytes: user.photoBytes,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Edit Profile'),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: [
                      Expanded(
                        child: _StatPill(
                          label: 'Favorites',
                          value: '${favoriteItems.length}',
                          color: Colors.redAccent,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: _StatPill(
                          label: 'Unread',
                          value: '$unreadCount',
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (user != null) ...[
            const SizedBox(height: AppSpacing.lg),
            Text('Account Details', style: textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            Card(
              child: Column(
                children: [
                  _AccountDetail(
                    icon: Icons.email_outlined,
                    label: 'Email',
                    value: user.email,
                  ),
                  const Divider(height: 1),
                  _AccountDetail(
                    icon: Icons.calendar_today_outlined,
                    label: 'Member since',
                    value: _memberSince(context, user.createdAt),
                  ),
                  const Divider(height: 1),
                  _AccountDetail(
                    icon: Icons.badge_outlined,
                    label: 'Account ID',
                    value: user.id.length > 12
                        ? user.id.substring(0, 12)
                        : user.id,
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
          Row(
            children: [
              Expanded(
                child: Text('Activity History', style: textTheme.titleMedium),
              ),
              if (activities.isNotEmpty)
                Text(
                  'Recent',
                  style: textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Card(
            child: activities.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Row(
                      children: [
                        Icon(
                          Icons.history_rounded,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Text(
                            'Your recent content and favorite activity will '
                            'appear here.',
                            style: textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                : Column(
                    children: [
                      for (var index = 0; index < activities.length; index++)
                        Column(
                          children: [
                            _ActivityTile(activity: activities[index]),
                            if (index < activities.length - 1)
                              const Divider(height: 1, indent: 64),
                          ],
                        ),
                    ],
                  ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Card(
            child: ListTile(
              leading: const Icon(Icons.settings_outlined),
              title: const Text('Settings'),
              subtitle: const Text(
                'Appearance, notifications, privacy and account',
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const SettingsScreen(),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          FilledButton.icon(
            onPressed: () async {
              await auth.logout();
              if (!context.mounted) return;
              Navigator.of(context).pushReplacement(
                MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
              );
            },
            icon: const Icon(Icons.logout_rounded),
            label: Text(user != null ? 'Sign Out' : 'Go to Sign In'),
          ),
        ],
      ),
    );
  }
}

class _AccountDetail extends StatelessWidget {
  const _AccountDetail({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return ListTile(
      leading: Icon(icon, color: colorScheme.onSurfaceVariant),
      title: Text(label, style: textTheme.bodySmall),
      subtitle: Text(value, style: textTheme.bodyMedium),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({required this.activity});

  final AppActivity activity;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final time = MaterialLocalizations.of(context)
        .formatTimeOfDay(TimeOfDay.fromDateTime(activity.occurredAt));
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: activity.accentColor.withValues(alpha: 0.12),
        child: Icon(activity.icon, color: activity.accentColor, size: 20),
      ),
      title: Text(activity.title, style: textTheme.titleSmall),
      subtitle: Text(activity.description),
      trailing: Text(
        time,
        style: textTheme.labelSmall?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Column(
        children: [
          Text(value, style: textTheme.headlineSmall?.copyWith(color: color)),
          Text(label, style: textTheme.labelSmall),
        ],
      ),
    );
  }
}
