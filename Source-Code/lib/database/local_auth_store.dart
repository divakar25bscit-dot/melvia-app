import '../models/user_model.dart';

/// Local user store keeping registered accounts keyed by normalized email.
class LocalAuthStore {
  final Map<String, UserModel> _usersByEmail = {};
  String? _activeEmail;

  UserModel? findByEmail(String email) {
    return _usersByEmail[email.trim().toLowerCase()];
  }

  void saveUser(UserModel user) {
    _usersByEmail[user.email.trim().toLowerCase()] = user;
  }

  void setActiveEmail(String? email) {
    _activeEmail = email?.trim().toLowerCase();
  }

  UserModel? get activeUser {
    final email = _activeEmail;
    if (email == null) return null;
    return _usersByEmail[email];
  }

  void clear() {
    _usersByEmail.clear();
    _activeEmail = null;
  }
}
