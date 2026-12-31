import 'package:material_ui/material_ui.dart';

import '../themes/app_colors.dart';

enum MediaType { audio, video }

class MediaItem {
  const MediaItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.duration,
    required this.type,
    required this.accentColor,
    required this.artworkPath,
  });

  final String id;
  final String title;
  final String subtitle;
  final Duration duration;
  final MediaType type;
  final Color accentColor;
  final String artworkPath;

  static const List<MediaItem> samples = [
    MediaItem(
      id: 'audio-1',
      title: 'Calm Ocean Breathing',
      subtitle: 'Melvia Audio • Ambient Wellness',
      duration: Duration(minutes: 3, seconds: 20),
      type: MediaType.audio,
      accentColor: AppColors.secondary,
      artworkPath: 'assets/images/onboarding_benefits.png',
    ),
    MediaItem(
      id: 'audio-2',
      title: 'Morning Focus Soundscape',
      subtitle: 'Melvia Audio • Deep Work',
      duration: Duration(minutes: 5, seconds: 0),
      type: MediaType.audio,
      accentColor: AppColors.primary,
      artworkPath: 'assets/images/onboarding_intro.png',
    ),
    MediaItem(
      id: 'video-1',
      title: 'Guided Mindful Reset',
      subtitle: 'Melvia Video • 1080p • Wellness',
      duration: Duration(minutes: 2, seconds: 45),
      type: MediaType.video,
      accentColor: AppColors.primary,
      artworkPath: 'assets/images/onboarding_features.png',
    ),
    MediaItem(
      id: 'video-2',
      title: 'Desk Stretch Routine',
      subtitle: 'Melvia Video • 1080p • Focus Break',
      duration: Duration(minutes: 4, seconds: 10),
      type: MediaType.video,
      accentColor: AppColors.accent,
      artworkPath: 'assets/images/onboarding_benefits.png',
    ),
  ];
}
