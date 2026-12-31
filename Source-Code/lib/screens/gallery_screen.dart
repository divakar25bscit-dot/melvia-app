import 'package:material_ui/material_ui.dart';

import '../themes/app_colors.dart';
import '../themes/app_spacing.dart';
import 'image_preview_screen.dart';

class GalleryImageItem {
  const GalleryImageItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.assetPath,
    required this.accentColor,
  });

  final String id;
  final String title;
  final String subtitle;
  final String assetPath;
  final Color accentColor;
}

class GalleryScreen extends StatelessWidget {
  const GalleryScreen({super.key});

  static const List<GalleryImageItem> items = [
    GalleryImageItem(
      id: 'gallery-1',
      title: 'Clarity & Flow',
      subtitle: 'Melvia visual identity — flowing waves and balance.',
      assetPath: 'assets/images/onboarding_intro.png',
      accentColor: AppColors.primary,
    ),
    GalleryImageItem(
      id: 'gallery-2',
      title: 'Smart Features',
      subtitle: 'Planning cards, insights, and mindful reminders.',
      assetPath: 'assets/images/onboarding_features.png',
      accentColor: AppColors.secondary,
    ),
    GalleryImageItem(
      id: 'gallery-3',
      title: 'Peace of Mind',
      subtitle: 'Protective design focused on growth and privacy.',
      assetPath: 'assets/images/onboarding_benefits.png',
      accentColor: AppColors.accent,
    ),
    GalleryImageItem(
      id: 'gallery-4',
      title: 'Melvia Emblem',
      subtitle: 'Official indigo-to-teal geometric brand mark.',
      assetPath: 'assets/icons/melvia_icon.png',
      accentColor: AppColors.primaryDark,
    ),
  ];

  void _openPreview(BuildContext context, int initialIndex) {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        pageBuilder: (context, animation, secondaryAnimation) =>
            ImagePreviewScreen(
          items: items,
          initialIndex: initialIndex,
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(opacity: curved, child: child);
        },
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Gallery')),
      body: GridView.builder(
        padding: AppSpacing.screenPadding,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: AppSpacing.md,
          crossAxisSpacing: AppSpacing.md,
          childAspectRatio: 0.82,
        ),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          return Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => _openPreview(context, index),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Container(
                      color: item.accentColor.withValues(alpha: 0.08),
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      child: Hero(
                        tag: item.id,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusMd,
                          ),
                          child: Image.asset(
                            item.assetPath,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleSmall,
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          item.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
