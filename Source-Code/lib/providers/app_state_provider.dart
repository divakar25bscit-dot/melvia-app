import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../database/app_history_store.dart';
import '../database/favorites_store.dart';
import '../database/content_store.dart';
import '../database/notification_store.dart';
import '../models/app_activity.dart';
import '../models/content_item.dart';
import '../models/melvia_notification.dart';
import '../services/home_content_service.dart';

class AppStateProvider extends ChangeNotifier {
  AppStateProvider({
    FavoritesStore? favoritesStore,
    ContentStore? contentStore,
    NotificationStore? notificationStore,
    AppHistoryStore? historyStore,
  }) : _favoritesStore = favoritesStore ?? FavoritesStore(),
       _contentStore = contentStore ?? ContentStore(),
       _notificationStore = notificationStore ?? NotificationStore(),
       _historyStore = historyStore ?? AppHistoryStore(),
       _allItems = [
         ...HomeContentService.featuredItems,
         ...HomeContentService.initialRecentItems,
       ];

  final FavoritesStore _favoritesStore;
  final ContentStore _contentStore;
  final NotificationStore _notificationStore;
  final AppHistoryStore _historyStore;
  final List<ContentItem> _allItems;
  final Set<String> _favoriteIds = Set<String>.from(
    FavoritesStore.defaultSeedIds,
  );
  Future<void> _favoriteWrites = Future<void>.value();
  final List<String> _searchHistory = ['Focus', 'Morning Clarity'];
  final List<AppActivity> _activityHistory = [];
  bool _favoritesLoaded = false;
  List<ContentItem>? _allItemsSnapshot;
  Set<String>? _favoriteIdsSnapshot;
  List<ContentItem>? _favoriteItemsSnapshot;
  List<AppActivity>? _activityHistorySnapshot;
  List<MelviaNotification>? _notificationsSnapshot;
  List<String>? _searchHistorySnapshot;

  bool get favoritesLoaded => _favoritesLoaded;

  Future<void> loadPersistedData() async {
    final items = await _contentStore.loadItems();
    final saved = await _favoritesStore.loadFavorites();
    final loadedNotifications = await _notificationStore.load(_notifications);
    final loadedActivity = await _historyStore.loadActivityHistory();
    final loadedSearchHistory = await _historyStore.loadSearchHistory(
      _searchHistory,
    );
    if (items.isNotEmpty) {
      _allItems
        ..clear()
        ..addAll(items);
    }
    _favoriteIds
      ..clear()
      ..addAll(saved);
    _notifications
      ..clear()
      ..addAll(loadedNotifications);
    _activityHistory
      ..clear()
      ..addAll(loadedActivity);
    _searchHistory
      ..clear()
      ..addAll(loadedSearchHistory);
    _favoritesLoaded = true;
    _allItemsSnapshot = null;
    _favoriteIdsSnapshot = null;
    _favoriteItemsSnapshot = null;
    _notificationsSnapshot = null;
    _activityHistorySnapshot = null;
    _searchHistorySnapshot = null;
    notifyListeners();
  }

  final List<MelviaNotification> _notifications = [
    MelviaNotification(
      id: 'notif-1',
      title: 'Daily Focus Ready',
      message: 'Your 25-minute Deep Focus Session is queued for today.',
      createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
      icon: Icons.bolt_rounded,
      accentColor: Color(0xFF4F46E5),
    ),
    MelviaNotification(
      id: 'notif-2',
      title: 'Weekly Streak Milestone',
      message: 'You completed your morning checklist 4 days in a row!',
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      icon: Icons.emoji_events_outlined,
      accentColor: Color(0xFFD97706),
    ),
    MelviaNotification(
      id: 'notif-3',
      title: 'Evening Wind-Down',
      message: 'Set aside 10 minutes tonight for mindful breathing.',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      icon: Icons.nights_stay_outlined,
      accentColor: Color(0xFF0D9488),
      isRead: true,
    ),
  ];

  List<ContentItem> get allItems =>
      _allItemsSnapshot ??= List.unmodifiable(_allItems);

  Set<String> get favoriteIds =>
      _favoriteIdsSnapshot ??= Set.unmodifiable(_favoriteIds);

  List<ContentItem> get favoriteItems =>
      _favoriteItemsSnapshot ??= List.unmodifiable(
        _allItems.where((item) => _favoriteIds.contains(item.id)),
      );

  List<AppActivity> get activityHistory =>
      _activityHistorySnapshot ??= List.unmodifiable(_activityHistory);

  List<MelviaNotification> get notifications =>
      _notificationsSnapshot ??= List.unmodifiable(_notifications);

  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  bool isFavorite(String id) => _favoriteIds.contains(id);

  Future<void> toggleFavorite(String id) async {
    final wasFavorite = _favoriteIds.remove(id);
    if (!wasFavorite) {
      _favoriteIds.add(id);
    }
    _favoriteIdsSnapshot = null;
    _favoriteItemsSnapshot = null;
    final item = allItems.where((candidate) => candidate.id == id).firstOrNull;
    final activity = item == null
        ? null
        : _recordActivity(
            title: wasFavorite ? 'Removed favorite' : 'Saved favorite',
            description: item.title,
            icon: wasFavorite ? Icons.favorite_border_rounded : Icons.favorite,
            accentColor: Colors.redAccent,
          );
    notifyListeners();

    final snapshot = Set<String>.from(_favoriteIds);
    final write = _favoriteWrites.then(
      (_) => _favoritesStore.saveFavorites(snapshot),
    );
    _favoriteWrites = write.then<void>(
      (_) {},
      onError: (Object error, StackTrace stackTrace) {},
    );
    await Future.wait([
      write,
      if (activity != null) _historyStore.addActivity(activity),
    ]);
  }

  Future<void> recordItemOpened(ContentItem item) async {
    final activity = _recordActivity(
      title: 'Opened content',
      description: item.title,
      icon: item.icon,
      accentColor: item.accentColor,
    );
    notifyListeners();
    await _historyStore.addActivity(activity);
  }

  AppActivity _recordActivity({
    required String title,
    required String description,
    required IconData icon,
    required Color accentColor,
  }) {
    final activity = AppActivity(
      title: title,
      description: description,
      occurredAt: DateTime.now(),
      icon: icon,
      accentColor: accentColor,
    );
    _activityHistory.insert(0, activity);
    if (_activityHistory.length > 20) {
      _activityHistory.removeLast();
    }
    _activityHistorySnapshot = null;
    return activity;
  }

  Future<void> markNotificationRead(String id) async {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index == -1 || _notifications[index].isRead) return;
    _notifications[index] = _notifications[index].copyWith(isRead: true);
    _notificationsSnapshot = null;
    notifyListeners();
    await _notificationStore.markRead(id);
  }

  Future<void> markAllRead() async {
    var changed = false;
    for (var i = 0; i < _notifications.length; i++) {
      if (!_notifications[i].isRead) {
        _notifications[i] = _notifications[i].copyWith(isRead: true);
        changed = true;
      }
    }
    if (changed) {
      _notificationsSnapshot = null;
      notifyListeners();
      await _notificationStore.markAllRead();
    }
  }

  Future<void> clearNotifications() async {
    if (_notifications.isEmpty) return;
    _notifications.clear();
    _notificationsSnapshot = null;
    notifyListeners();
    await _notificationStore.clear();
  }

  List<String> get searchHistory =>
      _searchHistorySnapshot ??= List.unmodifiable(_searchHistory);

  Future<void> addSearchQuery(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;
    _searchHistory.removeWhere(
      (entry) => entry.toLowerCase() == trimmed.toLowerCase(),
    );
    _searchHistory.insert(0, trimmed);
    if (_searchHistory.length > 8) {
      _searchHistory.removeLast();
    }
    _searchHistorySnapshot = null;
    notifyListeners();
    await _historyStore.saveSearchHistory(_searchHistory);
  }

  Future<void> removeSearchQuery(String query) async {
    final removed = _searchHistory.remove(query);
    if (!removed) return;
    _searchHistorySnapshot = null;
    notifyListeners();
    await _historyStore.saveSearchHistory(_searchHistory);
  }

  Future<void> clearSearchHistory() async {
    if (_searchHistory.isEmpty) return;
    _searchHistory.clear();
    _searchHistorySnapshot = null;
    notifyListeners();
    await _historyStore.saveSearchHistory(_searchHistory);
  }

  Future<void> clearActivityHistory() async {
    if (_activityHistory.isEmpty) return;
    _activityHistory.clear();
    _activityHistorySnapshot = null;
    notifyListeners();
    await _historyStore.clearActivityHistory();
  }
}
