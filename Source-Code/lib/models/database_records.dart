class UserPreference {
  const UserPreference({required this.key, required this.value});

  final String key;
  final String value;

  Map<String, Object> toDatabaseMap() => {
    'preference_key': key,
    'preference_value': value,
  };

  factory UserPreference.fromDatabaseMap(Map<String, Object?> map) {
    return UserPreference(
      key: map['preference_key']! as String,
      value: map['preference_value']! as String,
    );
  }
}

class FavoriteRecord {
  const FavoriteRecord({required this.itemId, required this.savedAt});

  final String itemId;
  final DateTime savedAt;

  Map<String, Object> toDatabaseMap() => {
    'item_id': itemId,
    'saved_at': savedAt.toIso8601String(),
  };

  factory FavoriteRecord.fromDatabaseMap(Map<String, Object?> map) {
    return FavoriteRecord(
      itemId: map['item_id']! as String,
      savedAt: DateTime.parse(map['saved_at']! as String),
    );
  }
}
