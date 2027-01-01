# melvia

A new Flutter project.

## Local database

Melvia stores app data in a versioned SQLite database (`melvia.db`) through
`sqflite`. The schema covers content categories and items, user preferences,
favorites, local accounts, notifications, activity history, and search history.
Favorites and settings from the previous SharedPreferences implementation are
imported into SQLite on first launch.

Android and iOS use the native SQLite plugin. Windows and Linux use the FFI
factory; web uses SQLite WebAssembly backed by IndexedDB. If the web database
assets need to be regenerated after upgrading `sqflite_common_ffi_web`, run
`dart run sqflite_common_ffi_web:setup` from this directory.

## API service

`ApiService` provides JSON GET, POST, PUT, and DELETE requests with a configurable
base URI. Provide a decoder when mapping JSON into a typed model. It exposes
`isLoading`, `activeRequests`, and `lastError` as a `ChangeNotifier`; request
failures are thrown as `ApiException`.

```dart
final api = ApiService(baseUri: Uri.parse('https://api.example.com/v1/'));
final item = await api.get<Map<String, Object?>>(
  'items/1',
  decode: (json) => Map<String, Object?>.from(json! as Map),
);
```

An injected `http.Client` can be used to customize or test requests. The
service closes only clients that it creates itself.

## Application state

`MelviaApp` provides `AuthProvider`, `AppStateProvider`, and `SettingsProvider`
application-wide with Provider. State and persistence logic stay in those
providers and their stores, outside the screens. Use `context.read<T>()` for
actions and `context.select<T, R>()` or `Selector<T, R>` for the specific state
a widget displays, so unrelated notifications do not rebuild it.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
