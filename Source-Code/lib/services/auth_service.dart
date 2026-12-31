import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import '../database/local_auth_store.dart';
import '../models/user_model.dart';

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Secure local authentication service using per-user random salts and
/// iterated SHA-256 password hashing with constant-time comparison.
class AuthService {
  AuthService({LocalAuthStore? store}) : _store = store ?? LocalAuthStore();

  final LocalAuthStore _store;
  static const int _iterations = 10000;
  static final Random _random = Random.secure();
  UserModel? _currentUser;

  UserModel? get currentUser => _currentUser;

  Future<void> restoreSession() async {
    _currentUser = await _store.activeUser;
  }

  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final normalizedName = name.trim();
    final normalizedEmail = email.trim().toLowerCase();

    final existing = await _store.findByEmail(normalizedEmail);
    if (existing != null) {
      throw const AuthException('An account with this email already exists.');
    }

    final saltBytes = List<int>.generate(16, (_) => _random.nextInt(256));
    final salt = base64UrlEncode(saltBytes);
    final hash = _hashPassword(password, salt);

    final user = UserModel(
      id: base64UrlEncode(List<int>.generate(12, (_) => _random.nextInt(256))),
      name: normalizedName,
      email: normalizedEmail,
      passwordHash: hash,
      salt: salt,
      createdAt: DateTime.now(),
    );

    await _store.saveUser(user);
    await _store.setActiveUser(user);
    _currentUser = user;
    return user;
  }

  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final user = await _store.findByEmail(normalizedEmail);
    if (user == null) {
      throw const AuthException('Invalid email or password.');
    }

    final candidateHash = _hashPassword(password, user.salt);
    if (!_constantTimeEquals(candidateHash, user.passwordHash)) {
      throw const AuthException('Invalid email or password.');
    }

    await _store.setActiveUser(user);
    _currentUser = user;
    return user;
  }

  Future<UserModel> updateProfile({
    required String name,
    required String email,
    Uint8List? photoBytes,
  }) async {
    final user = _currentUser;
    if (user == null) {
      throw const AuthException('Sign in before editing your profile.');
    }

    final normalizedName = name.trim();
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedName.isEmpty) {
      throw const AuthException('Enter your name.');
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(normalizedEmail)) {
      throw const AuthException('Enter a valid email address.');
    }

    final existingUser = await _store.findByEmail(normalizedEmail);
    if (existingUser != null && existingUser.id != user.id) {
      throw const AuthException('An account with this email already exists.');
    }

    final updatedUser = user.copyWith(
      name: normalizedName,
      email: normalizedEmail,
      photoBytes: photoBytes,
    );
    await _store.updateUser(updatedUser);
    _currentUser = updatedUser;
    return updatedUser;
  }

  Future<void> logout() async {
    await _store.setActiveUser(null);
    _currentUser = null;
  }

  String _hashPassword(String password, String salt) {
    List<int> digest = utf8.encode('$salt:$password');
    for (var i = 0; i < _iterations; i++) {
      digest = sha256.convert(digest).bytes;
    }
    return base64UrlEncode(digest);
  }

  bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }
}
