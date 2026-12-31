// ignore_for_file: non_const_argument_for_const_parameter

import 'package:material_ui/material_ui.dart';

class MelviaNotification {
  const MelviaNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.createdAt,
    required this.icon,
    required this.accentColor,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String message;
  final DateTime createdAt;
  final IconData icon;
  final Color accentColor;
  final bool isRead;

  MelviaNotification copyWith({bool? isRead}) {
    return MelviaNotification(
      id: id,
      title: title,
      message: message,
      createdAt: createdAt,
      icon: icon,
      accentColor: accentColor,
      isRead: isRead ?? this.isRead,
    );
  }

  Map<String, Object?> toDatabaseMap() => {
    'id': id,
    'title': title,
    'message': message,
    'created_at': createdAt.toIso8601String(),
    'is_read': isRead ? 1 : 0,
    'icon_code_point': icon.codePoint,
    'icon_font_family': icon.fontFamily,
    'icon_font_package': icon.fontPackage,
    'accent_color': accentColor.toARGB32(),
  };

  factory MelviaNotification.fromDatabaseMap(Map<String, Object?> map) {
    return MelviaNotification(
      id: map['id']! as String,
      title: map['title']! as String,
      message: map['message']! as String,
      createdAt: DateTime.parse(map['created_at']! as String),
      isRead: (map['is_read']! as int) == 1,
      icon: IconData(
        map['icon_code_point']! as int,
        fontFamily: map['icon_font_family'] as String?,
        fontPackage: map['icon_font_package'] as String?,
      ),
      accentColor: Color(map['accent_color']! as int),
    );
  }
}
