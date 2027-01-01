import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/content_item.dart';
import '../providers/app_state_provider.dart';
import '../services/home_content_service.dart';
import '../themes/app_spacing.dart';
import 'category_detail_screen.dart';
import 'gallery_screen.dart';
import 'item_detail_screen.dart';
import 'media_player_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  String _selectedCategoryId = 'all';

  @override
  Widget build(BuildContext context) {
    final (allItems, favoriteIds) = context
        .select<AppStateProvider, (List<ContentItem>, Set<String>)>(
          (state) => (state.allItems, state.favoriteIds),
        );
    final appState = context.read<AppStateProvider>();
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    final browseCategories = HomeContentService.categories
        .where((c) => c.id != 'all')
        .toList();

    final items = allItems.where((item) {
      return _selectedCategoryId == 'all' ||
          item.categoryId == _selectedCategoryId;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore'),
        actions: [
          IconButton(
            tooltip: 'Media Player',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const MediaPlayerScreen(),
                ),
              );
            },
            icon: const Icon(Icons.play_circle_outline_rounded),
          ),
          IconButton(
            tooltip: 'Gallery',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const GalleryScreen()),
              );
            },
            icon: const Icon(Icons.photo_library_outlined),
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          // Visual Category Cards
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: Text('Browse Categories', style: textTheme.titleMedium),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            sliver: SliverList.separated(
              itemCount: browseCategories.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                final category = browseCategories[index];
                final count = allItems
                    .where((item) => item.categoryId == category.id)
                    .length;
                return _CategoryBannerCard(
                  category: category,
                  itemCount: count,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            CategoryDetailScreen(category: category),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // Filterable Items Grid
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.xxl,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: Text('All Content', style: textTheme.titleMedium),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                itemCount: HomeContentService.categories.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: AppSpacing.sm),
                itemBuilder: (context, index) {
                  final category = HomeContentService.categories[index];
                  final isSelected = category.id == _selectedCategoryId;
                  return ChoiceChip(
                    selected: isSelected,
                    showCheckmark: false,
                    avatar: Icon(
                      category.icon,
                      size: 16,
                      color: isSelected ? Colors.white : category.color,
                    ),
                    label: Text(category.label),
                    selectedColor: category.color,
                    labelStyle: textTheme.labelMedium?.copyWith(
                      color: isSelected ? Colors.white : colorScheme.onSurface,
                    ),
                    onSelected: (_) {
                      setState(() => _selectedCategoryId = category.id);
                    },
                  );
                },
              ),
            ),
          ),
          SliverPadding(
            padding: AppSpacing.screenPadding,
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: AppSpacing.md,
                crossAxisSpacing: AppSpacing.md,
                childAspectRatio: 0.92,
              ),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                final isFav = favoriteIds.contains(item.id);
                return Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ItemDetailScreen(item: item),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(AppSpacing.sm),
                                decoration: BoxDecoration(
                                  color: item.accentColor.withValues(
                                    alpha: 0.14,
                                  ),
                                  borderRadius: BorderRadius.circular(
                                    AppSpacing.radiusMd,
                                  ),
                                ),
                                child: Icon(
                                  item.icon,
                                  color: item.accentColor,
                                  size: 22,
                                ),
                              ),
                              const Spacer(),
                              IconButton(
                                tooltip: isFav
                                    ? 'Remove from favorites'
                                    : 'Add to favorites',
                                visualDensity: VisualDensity.compact,
                                onPressed: () =>
                                    appState.toggleFavorite(item.id),
                                icon: Icon(
                                  isFav
                                      ? Icons.favorite_rounded
                                      : Icons.favorite_border_rounded,
                                  color: isFav
                                      ? Colors.redAccent
                                      : colorScheme.outline,
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Text(
                            item.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleSmall,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            item.metaLabel,
                            style: textTheme.labelSmall?.copyWith(
                              color: item.accentColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryBannerCard extends StatelessWidget {
  const _CategoryBannerCard({
    required this.category,
    required this.itemCount,
    required this.onTap,
  });

  final ContentCategory category;
  final int itemCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: category.color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                padding: const EdgeInsets.all(AppSpacing.xs),
                child: category.imagePath != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusSm,
                        ),
                        child: Image.asset(
                          category.imagePath!,
                          fit: BoxFit.contain,
                        ),
                      )
                    : Icon(category.icon, color: category.color, size: 28),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(category.icon, size: 16, color: category.color),
                        const SizedBox(width: AppSpacing.xs),
                        Text(category.label, style: textTheme.titleSmall),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      category.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '$itemCount items',
                      style: textTheme.labelSmall?.copyWith(
                        color: category.color,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: colorScheme.outline),
            ],
          ),
        ),
      ),
    );
  }
}
