import 'package:get_storage/get_storage.dart';

class StorageService {
  static final GetStorage _storage = GetStorage();
  
  static const String usersKey = 'users';
  static const String currentUserKey = 'current_user';
  static const String isLoggedInKey = 'is_logged_in';

  // Users
  void saveUsers(List<Map<String, dynamic>> users) {
    _storage.write(usersKey, users);
  }

  List<Map<String, dynamic>> getUsers() {
    return _storage.read<List<dynamic>>(usersKey)?.cast<Map<String, dynamic>>() ?? [];
  }

  void addUser(Map<String, dynamic> user) {
    final users = getUsers();
    users.add(user);
    saveUsers(users);
  }

  // Current User
  void saveCurrentUser(Map<String, dynamic>? user) {
    if (user != null) {
      _storage.write(currentUserKey, user);
    } else {
      _storage.remove(currentUserKey);
    }
  }

  Map<String, dynamic>? getCurrentUser() {
    return _storage.read<Map<String, dynamic>>(currentUserKey);
  }

  // Login Status
  void setLoggedIn(bool status) {
    _storage.write(isLoggedInKey, status);
  }

  bool isLoggedIn() {
    return _storage.read<bool>(isLoggedInKey) ?? false;
  }

  // Clear all auth data
  void clearAuthData() {
    _storage.remove(currentUserKey);
    _storage.write(isLoggedInKey, false);
  }
}