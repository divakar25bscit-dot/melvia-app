import 'package:material_ui/material_ui.dart';

import '../providers/app_state_provider.dart';
import '../services/home_content_service.dart';
import '../themes/app_spacing.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  String _selectedCategoryId = 'all';

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    final items = appState.allItems.where((item) {
      return _selectedCategoryId == 'all' ||
          item.categoryId == _selectedCategoryId;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Explore')),
      body: Column(
        children: [
          SizedBox(
            height: 48,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.xs,
              ),
              itemCount: HomeContentService.categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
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
          Expanded(
            child: GridView.builder(
              padding: AppSpacing.screenPadding,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: AppSpacing.md,
                crossAxisSpacing: AppSpacing.md,
                childAspectRatio: 0.92,
              ),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                final isFav = appState.isFavorite(item.id);
                return Card(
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
                                color: item.accentColor.withValues(alpha: 0.14),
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
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
