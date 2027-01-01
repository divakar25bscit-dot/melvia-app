import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/app_state_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/settings_provider.dart';
import '../themes/app_spacing.dart';
import 'login_screen.dart';
import 'profile_edit_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const Map<String, String> _languages = {
    'en': 'English',
    'es': 'Spanish',
    'hi': 'Hindi',
  };

  Future<void> _confirmClearHistory(
    BuildContext context,
    AppStateProvider appState,
    bool activityHistory,
  ) async {
    final clear = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          activityHistory ? 'Clear activity history?' : 'Clear search history?',
        ),
        content: const Text('This data is stored locally on this device.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (clear != true) return;
    if (activityHistory) {
      await appState.clearActivityHistory();
    } else {
      await appState.clearSearchHistory();
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Local history cleared.')));
  }

  Future<void> _signOut(BuildContext context, AuthProvider auth) async {
    final signOut = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text('You can sign in again at any time.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    if (signOut != true || !context.mounted) return;
    await auth.logout();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final (
      themeMode,
      languageCode,
      notificationsEnabled,
      dailyRemindersEnabled,
      weeklySummaryEnabled,
    ) = context.select<SettingsProvider, (ThemeMode, String, bool, bool, bool)>(
      (state) => (
        state.themeMode,
        state.languageCode,
        state.notificationsEnabled,
        state.dailyRemindersEnabled,
        state.weeklySummaryEnabled,
      ),
    );
    final user = context.select((AuthProvider auth) => auth.currentUser);
    final settings = context.read<SettingsProvider>();
    final appState = context.read<AppStateProvider>();
    final auth = context.read<AuthProvider>();
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          Text('Appearance', style: textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: SegmentedButton<ThemeMode>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(
                    value: ThemeMode.system,
                    icon: Icon(Icons.settings_suggest_outlined),
                    label: Text('System'),
                  ),
                  ButtonSegment(
                    value: ThemeMode.light,
                    icon: Icon(Icons.light_mode_outlined),
                    label: Text('Light'),
                  ),
                  ButtonSegment(
                    value: ThemeMode.dark,
                    icon: Icon(Icons.dark_mode_outlined),
                    label: Text('Dark'),
                  ),
                ],
                selected: {themeMode},
                onSelectionChanged: (selection) {
                  settings.setThemeMode(selection.first);
                },
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text('Notification Preferences', style: textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.notifications_active_outlined),
                  title: const Text('Notifications'),
                  subtitle: const Text('Enable Melvia notifications'),
                  value: notificationsEnabled,
                  onChanged: settings.setNotificationsEnabled,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.wb_sunny_outlined),
                  title: const Text('Daily reminders'),
                  subtitle: const Text('Focus and wellness reminders'),
                  value: dailyRemindersEnabled,
                  onChanged: notificationsEnabled
                      ? settings.setDailyRemindersEnabled
                      : null,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.insights_outlined),
                  title: const Text('Weekly summary'),
                  subtitle: const Text('A recap of your weekly activity'),
                  value: weeklySummaryEnabled,
                  onChanged: notificationsEnabled
                      ? settings.setWeeklySummaryEnabled
                      : null,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text('Language', style: textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Card(
            child: ListTile(
              leading: const Icon(Icons.language_rounded),
              title: const Text('Preferred language'),
              subtitle: const Text('Choose your language preference'),
              trailing: DropdownButton<String>(
                value: _languages.containsKey(languageCode)
                    ? languageCode
                    : 'en',
                underline: const SizedBox.shrink(),
                items: _languages.entries
                    .map(
                      (language) => DropdownMenuItem<String>(
                        value: language.key,
                        child: Text(language.value),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) settings.setLanguageCode(value);
                },
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text('Privacy & Security', style: textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.history_rounded),
                  title: const Text('Clear activity history'),
                  subtitle: const Text('Remove recent content activity'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _confirmClearHistory(context, appState, true),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.manage_search_rounded),
                  title: const Text('Clear search history'),
                  subtitle: const Text('Remove recent searches'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _confirmClearHistory(context, appState, false),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text('Account Management', style: textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.account_circle_outlined),
                  title: Text(user?.name ?? 'Guest'),
                  subtitle: Text(user?.email ?? 'Not signed in'),
                ),
                if (user != null) ...[
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.edit_outlined),
                    title: const Text('Edit profile'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ProfileEditScreen(
                            initialName: user.name,
                            initialEmail: user.email,
                            initialPhotoBytes: user.photoBytes,
                          ),
                        ),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.logout_rounded),
                    title: const Text('Sign out'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => _signOut(context, auth),
                  ),
                ] else
                  ListTile(
                    leading: const Icon(Icons.login_rounded),
                    title: const Text('Sign in'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const LoginScreen(),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
