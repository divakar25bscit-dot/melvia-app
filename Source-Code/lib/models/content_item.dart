// ignore_for_file: non_const_argument_for_const_parameter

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

  Map<String, Object?> toDatabaseMap() => {
    'id': id,
    'label': label,
    'icon_code_point': icon.codePoint,
    'icon_font_family': icon.fontFamily,
    'icon_font_package': icon.fontPackage,
    'color': color.toARGB32(),
    'description': description,
    'image_path': imagePath,
  };

  factory ContentCategory.fromDatabaseMap(Map<String, Object?> map) {
    return ContentCategory(
      id: map['id']! as String,
      label: map['label']! as String,
      icon: IconData(
        map['icon_code_point']! as int,
        fontFamily: map['icon_font_family'] as String?,
        fontPackage: map['icon_font_package'] as String?,
      ),
      color: Color(map['color']! as int),
      description: map['description']! as String,
      imagePath: map['image_path'] as String?,
    );
  }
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

  Map<String, Object?> toDatabaseMap() => {
    'id': id,
    'title': title,
    'subtitle': subtitle,
    'category_id': categoryId,
    'meta_label': metaLabel,
    'icon_code_point': icon.codePoint,
    'icon_font_family': icon.fontFamily,
    'icon_font_package': icon.fontPackage,
    'accent_color': accentColor.toARGB32(),
    'is_featured': isFeatured ? 1 : 0,
    'last_accessed': lastAccessed,
  };

  factory ContentItem.fromDatabaseMap(Map<String, Object?> map) {
    return ContentItem(
      id: map['id']! as String,
      title: map['title']! as String,
      subtitle: map['subtitle']! as String,
      categoryId: map['category_id']! as String,
      metaLabel: map['meta_label']! as String,
      icon: IconData(
        map['icon_code_point']! as int,
        fontFamily: map['icon_font_family'] as String?,
        fontPackage: map['icon_font_package'] as String?,
      ),
      accentColor: Color(map['accent_color']! as int),
      isFeatured: (map['is_featured']! as int) == 1,
      lastAccessed: map['last_accessed'] as String?,
    );
  }
}
