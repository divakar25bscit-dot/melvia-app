import 'package:material_ui/material_ui.dart';

import '../providers/auth_provider.dart';
import '../themes/app_colors.dart';
import '../themes/app_spacing.dart';
import '../widgets/melvia_logo.dart';
import 'login_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = AuthScope.of(context);
    final user = auth.currentUser;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            MelviaLogo(size: 32),
            SizedBox(width: AppSpacing.sm),
            Text('Melvia'),
          ],
        ),
        actions: [
          if (user != null)
            IconButton(
              tooltip: 'Sign Out',
              onPressed: () {
                auth.logout();
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
                );
              },
              icon: const Icon(Icons.logout_rounded),
            ),
        ],
      ),
      body: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: AppColors.brandGradient,
              borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
            ),
            padding: AppSpacing.cardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user != null
                      ? 'Welcome, ${user.name}'
                      : 'Welcome to Melvia',
                  style: textTheme.headlineMedium?.copyWith(
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  user != null
                      ? user.email
                      : 'A modern Material 3 design system crafted for Android and iOS.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          Text('Brand Palette', style: textTheme.titleMedium),
          const SizedBox(height: AppSpacing.md),
          const Row(
            children: [
              Expanded(
                child: _ColorSwatchCard(
                  label: 'Primary',
                  color: AppColors.primary,
                ),
              ),
              SizedBox(width: AppSpacing.md),
              Expanded(
                child: _ColorSwatchCard(
                  label: 'Secondary',
                  color: AppColors.secondary,
                ),
              ),
              SizedBox(width: AppSpacing.md),
              Expanded(
                child: _ColorSwatchCard(
                  label: 'Accent',
                  color: AppColors.accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxl),
          Text('Design System', style: textTheme.titleMedium),
          const SizedBox(height: AppSpacing.md),
          Card(
            child: Padding(
              padding: AppSpacing.cardPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Typography & Surfaces', style: textTheme.titleSmall),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Consistent spacing, rounded corners, accessible contrast, and automatic light/dark mode support.',
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  FilledButton(
                    onPressed: () {},
                    child: const Text('Get Started'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ColorSwatchCard extends StatelessWidget {
  const _ColorSwatchCard({
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: [
            Container(
              height: 44,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(label, style: textTheme.labelMedium),
          ],
        ),
      ),
    );
  }
}
