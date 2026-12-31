// ignore_for_file: non_const_argument_for_const_parameter

import 'package:material_ui/material_ui.dart';

class AppActivity {
  const AppActivity({
    required this.title,
    required this.description,
    required this.occurredAt,
    required this.icon,
    required this.accentColor,
  });

  final String title;
  final String description;
  final DateTime occurredAt;
  final IconData icon;
  final Color accentColor;

  Map<String, Object?> toDatabaseMap() => {
    'title': title,
    'description': description,
    'occurred_at': occurredAt.toIso8601String(),
    'icon_code_point': icon.codePoint,
    'icon_font_family': icon.fontFamily,
    'icon_font_package': icon.fontPackage,
    'accent_color': accentColor.toARGB32(),
  };

  factory AppActivity.fromDatabaseMap(Map<String, Object?> map) {
    return AppActivity(
      title: map['title']! as String,
      description: map['description']! as String,
      occurredAt: DateTime.parse(map['occurred_at']! as String),
      icon: IconData(
        map['icon_code_point']! as int,
        fontFamily: map['icon_font_family'] as String?,
        fontPackage: map['icon_font_package'] as String?,
      ),
      accentColor: Color(map['accent_color']! as int),
    );
  }
}
