import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/content_item.dart';
import '../providers/app_state_provider.dart';
import '../services/home_content_service.dart';
import '../themes/app_spacing.dart';

class ItemDetailScreen extends StatefulWidget {
  const ItemDetailScreen({super.key, required this.item});

  final ContentItem item;

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {
  ContentItem get item => widget.item;

  bool _activityRecorded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_activityRecorded) return;
    _activityRecorded = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(context.read<AppStateProvider>().recordItemOpened(item));
      }
    });
  }

  ContentCategory? _findCategory() {
    for (final category in HomeContentService.categories) {
      if (category.id == item.categoryId) return category;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final (allItems, favoriteIds) = context
        .select<AppStateProvider, (List<ContentItem>, Set<String>)>(
          (state) => (state.allItems, state.favoriteIds),
        );
    final appState = context.read<AppStateProvider>();
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final isFav = favoriteIds.contains(item.id);
    final category = _findCategory();
    final related = allItems
        .where(
          (candidate) =>
              candidate.id != item.id &&
              candidate.categoryId == item.categoryId,
        )
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: isFav ? 'Remove from favorites' : 'Add to favorites',
            onPressed: () => appState.toggleFavorite(item.id),
            icon: Icon(
              isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: isFav ? Colors.redAccent : null,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          // Item Image / Hero Artwork
          Container(
            height: 220,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  item.accentColor.withValues(alpha: 0.16),
                  item.accentColor.withValues(alpha: 0.06),
                ],
              ),
              borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
              border: Border.all(
                color: item.accentColor.withValues(alpha: 0.2),
              ),
            ),
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: category?.imagePath != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                    child: Image.asset(
                      category!.imagePath!,
                      fit: BoxFit.contain,
                    ),
                  )
                : Icon(item.icon, size: 72, color: item.accentColor),
          ),
          const SizedBox(height: AppSpacing.xl),

          // Category badge + Title + Description
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: item.accentColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(item.icon, size: 14, color: item.accentColor),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    category?.label ?? item.categoryId,
                    style: textTheme.labelSmall?.copyWith(
                      color: item.accentColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(item.title, style: textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.sm),
          Text(
            item.subtitle,
            style: textTheme.bodyLarge?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),

          // Information Card
          Text('Information', style: textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Card(
            child: Column(
              children: [
                _InfoRow(
                  icon: Icons.category_outlined,
                  label: 'Category',
                  value: category?.label ?? item.categoryId,
                ),
                const Divider(),
                _InfoRow(
                  icon: Icons.label_outline_rounded,
                  label: 'Details',
                  value: item.metaLabel,
                ),
                const Divider(),
                _InfoRow(
                  icon: Icons.schedule_rounded,
                  label: 'Last Accessed',
                  value: item.lastAccessed ?? 'Not opened yet',
                ),
                const Divider(),
                _InfoRow(
                  icon: Icons.favorite_outline_rounded,
                  label: 'Saved',
                  value: isFav ? 'In Favorites' : 'Not saved',
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),

          // Primary CTA
          FilledButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(content: Text('Started "${item.title}"')),
                );
            },
            style: FilledButton.styleFrom(backgroundColor: item.accentColor),
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Text('Start Now'),
          ),

          // Related Content
          if (related.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xxl),
            Text('Related Content', style: textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            ...related.map(
              (rel) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Card(
                  child: ListTile(
                    leading: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: rel.accentColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusMd,
                        ),
                      ),
                      child: Icon(rel.icon, color: rel.accentColor),
                    ),
                    title: Text(rel.title, style: textTheme.titleSmall),
                    subtitle: Text(
                      rel.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall,
                    ),
                    trailing: Icon(
                      Icons.chevron_right_rounded,
                      color: colorScheme.outline,
                    ),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ItemDetailScreen(item: rel),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: colorScheme.onSurfaceVariant),
          const SizedBox(width: AppSpacing.md),
          Text(
            label,
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const Spacer(),
          Text(value, style: textTheme.titleSmall),
        ],
      ),
    );
  }
}
