import 'package:material_ui/material_ui.dart';

import '../models/content_item.dart';
import '../themes/app_colors.dart';

abstract final class SearchHelper {
  /// Multi-keyword matching across item title, subtitle, category, and meta label.
  static bool matchesKeywords(ContentItem item, String query) {
    final tokens = query
        .trim()
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((t) => t.isNotEmpty)
        .toList();
    if (tokens.isEmpty) return true;

    final haystack =
        '${item.title} ${item.subtitle} ${item.categoryId} ${item.metaLabel}'
            .toLowerCase();
    return tokens.every(haystack.contains);
  }

  /// Returns real-time title/category suggestions matching the active query.
  static List<String> buildSuggestions(
    List<ContentItem> items,
    String query,
  ) {
    final trimmed = query.trim().toLowerCase();
    if (trimmed.isEmpty) return const [];

    final matches = <String>{};
    for (final item in items) {
      if (item.title.toLowerCase().contains(trimmed)) {
        matches.add(item.title);
      } else if (matchesKeywords(item, trimmed)) {
        matches.add(item.title);
      }
      if (matches.length >= 5) break;
    }
    return matches.toList();
  }

  /// Builds a TextSpan highlighting the first matching keyword substring.
  static TextSpan highlightedSpan({
    required String text,
    required String query,
    required TextStyle baseStyle,
  }) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return TextSpan(text: text, style: baseStyle);

    final lowerText = text.toLowerCase();
    final lowerQuery = trimmed.toLowerCase();
    final index = lowerText.indexOf(lowerQuery);
    if (index == -1) return TextSpan(text: text, style: baseStyle);

    return TextSpan(
      style: baseStyle,
      children: [
        if (index > 0) TextSpan(text: text.substring(0, index)),
        TextSpan(
          text: text.substring(index, index + trimmed.length),
          style: baseStyle.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
        if (index + trimmed.length < text.length)
          TextSpan(text: text.substring(index + trimmed.length)),
      ],
    );
  }
}
