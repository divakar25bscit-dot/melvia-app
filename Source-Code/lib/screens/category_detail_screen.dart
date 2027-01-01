import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/content_item.dart';
import '../providers/app_state_provider.dart';
import '../themes/app_spacing.dart';
import 'item_detail_screen.dart';

class CategoryDetailScreen extends StatelessWidget {
  const CategoryDetailScreen({super.key, required this.category});

  final ContentCategory category;

  @override
  Widget build(BuildContext context) {
    final (allItems, favoriteIds) = context
        .select<AppStateProvider, (List<ContentItem>, Set<String>)>(
          (state) => (state.allItems, state.favoriteIds),
        );
    final appState = context.read<AppStateProvider>();
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    final items = allItems
        .where((item) => item.categoryId == category.id)
        .toList();

    return Scaffold(
      appBar: AppBar(title: Text(category.label)),
      body: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          // Hero header card
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  category.color,
                  category.color.withValues(alpha: 0.78),
                ],
              ),
              borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
            ),
            padding: AppSpacing.cardPadding,
            child: Row(
              children: [
                if (category.imagePath != null)
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                    ),
                    padding: const EdgeInsets.all(AppSpacing.xs),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      child: Image.asset(
                        category.imagePath!,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(category.icon, color: Colors.white, size: 18),
                          const SizedBox(width: AppSpacing.xs),
                          Text(
                            '${items.length} items',
                            style: textTheme.labelMedium?.copyWith(
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        category.label,
                        style: textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        category.description,
                        style: textTheme.bodySmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          Text('${category.label} Content', style: textTheme.titleMedium),
          const SizedBox(height: AppSpacing.md),
          if (items.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xxl),
                child: Center(
                  child: Text(
                    'No items in this category yet.',
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            )
          else
            ...items.map((item) {
              final isFav = favoriteIds.contains(item.id);
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Card(
                  child: ListTile(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ItemDetailScreen(item: item),
                        ),
                      );
                    },
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xs,
                    ),
                    leading: Container(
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
                    title: Text(item.title, style: textTheme.titleSmall),
                    subtitle: Text(
                      item.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    trailing: IconButton(
                      tooltip: isFav
                          ? 'Remove from favorites'
                          : 'Add to favorites',
                      onPressed: () => appState.toggleFavorite(item.id),
                      icon: Icon(
                        isFav
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: isFav ? Colors.redAccent : colorScheme.outline,
                      ),
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
