import 'package:material_ui/material_ui.dart';

import '../models/content_item.dart';
import '../themes/app_colors.dart';

class HomeContentService {
  static const List<ContentCategory> categories = [
    ContentCategory(
      id: 'all',
      label: 'All',
      icon: Icons.grid_view_rounded,
      color: AppColors.primary,
      description: 'Explore every curated session and note in Melvia.',
      imagePath: 'assets/images/onboarding_intro.png',
    ),
    ContentCategory(
      id: 'focus',
      label: 'Focus',
      icon: Icons.center_focus_strong_rounded,
      color: AppColors.primary,
      description: 'Deep work timers and distraction-free flow sessions.',
      imagePath: 'assets/images/onboarding_features.png',
    ),
    ContentCategory(
      id: 'wellness',
      label: 'Wellness',
      icon: Icons.spa_outlined,
      color: AppColors.secondary,
      description: 'Calm breathing, resets, and mindful evening routines.',
      imagePath: 'assets/images/onboarding_benefits.png',
    ),
    ContentCategory(
      id: 'habits',
      label: 'Habits',
      icon: Icons.check_circle_outline_rounded,
      color: AppColors.accent,
      description: 'Daily checklists and weekly reviews for steady growth.',
      imagePath: 'assets/images/onboarding_features.png',
    ),
    ContentCategory(
      id: 'notes',
      label: 'Notes',
      icon: Icons.edit_note_rounded,
      color: AppColors.info,
      description: 'Organize ideas, drafts, and personal reflections.',
      imagePath: 'assets/images/onboarding_intro.png',
    ),
  ];

  static const List<ContentItem> featuredItems = [
    ContentItem(
      id: 'feat-1',
      title: 'Deep Focus Session',
      subtitle: 'Block distractions with a guided 25-minute flow.',
      categoryId: 'focus',
      metaLabel: '25 min',
      icon: Icons.bolt_rounded,
      accentColor: AppColors.primary,
      isFeatured: true,
    ),
    ContentItem(
      id: 'feat-2',
      title: 'Mindful Reset',
      subtitle: 'Calm breathing and gentle reflection for busy days.',
      categoryId: 'wellness',
      metaLabel: '10 min',
      icon: Icons.self_improvement_rounded,
      accentColor: AppColors.secondary,
      isFeatured: true,
    ),
    ContentItem(
      id: 'feat-3',
      title: 'Weekly Habit Review',
      subtitle: 'Celebrate wins and fine-tune your upcoming goals.',
      categoryId: 'habits',
      metaLabel: '5 min',
      icon: Icons.insights_rounded,
      accentColor: AppColors.accent,
      isFeatured: true,
    ),
  ];

  static const List<ContentItem> initialRecentItems = [
    ContentItem(
      id: 'rec-1',
      title: 'Morning Clarity Checklist',
      subtitle: '3 of 5 priorities completed',
      categoryId: 'habits',
      metaLabel: 'Habits',
      icon: Icons.wb_sunny_outlined,
      accentColor: AppColors.accent,
      lastAccessed: '12m ago',
    ),
    ContentItem(
      id: 'rec-2',
      title: 'Project Ideas & Notes',
      subtitle: 'Updated draft with next milestones',
      categoryId: 'notes',
      metaLabel: 'Notes',
      icon: Icons.description_outlined,
      accentColor: AppColors.info,
      lastAccessed: '1h ago',
    ),
    ContentItem(
      id: 'rec-3',
      title: 'Evening Wind-Down',
      subtitle: 'Relaxation audio & gratitude prompt',
      categoryId: 'wellness',
      metaLabel: 'Wellness',
      icon: Icons.nights_stay_outlined,
      accentColor: AppColors.secondary,
      lastAccessed: 'Yesterday',
    ),
    ContentItem(
      id: 'rec-4',
      title: 'Sprint Planning Block',
      subtitle: 'Focused timer template saved',
      categoryId: 'focus',
      metaLabel: 'Focus',
      icon: Icons.timer_outlined,
      accentColor: AppColors.primary,
      lastAccessed: '2d ago',
    ),
  ];
}
