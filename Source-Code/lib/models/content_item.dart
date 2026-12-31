import 'package:material_ui/material_ui.dart';

class ContentCategory {
  const ContentCategory({
    required this.id,
    required this.label,
    required this.icon,
    required this.color,
    this.description = '',
    this.imagePath,
  });

  final String id;
  final String label;
  final IconData icon;
  final Color color;
  final String description;
  final String? imagePath;
}

class ContentItem {
  const ContentItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.categoryId,
    required this.metaLabel,
    required this.icon,
    required this.accentColor,
    this.isFeatured = false,
    this.lastAccessed,
  });

  final String id;
  final String title;
  final String subtitle;
  final String categoryId;
  final String metaLabel;
  final IconData icon;
  final Color accentColor;
  final bool isFeatured;
  final String? lastAccessed;

  ContentItem copyWith({String? lastAccessed}) {
    return ContentItem(
      id: id,
      title: title,
      subtitle: subtitle,
      categoryId: categoryId,
      metaLabel: metaLabel,
      icon: icon,
      accentColor: accentColor,
      isFeatured: isFeatured,
      lastAccessed: lastAccessed ?? this.lastAccessed,
    );
  }
}
