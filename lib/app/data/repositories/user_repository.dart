import '../models/user_model.dart';
import '../services/storage_service.dart';

class UserRepository {
  final StorageService _storageService = StorageService();

  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
  }) async {
    // Check if email already exists
    if (emailExists(email)) {
      throw Exception('Email already registered');
    }

    // Create new user
    final user = UserModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      email: email,
      password: password,
      createdAt: DateTime.now(),
    );

    // Save user
    _storageService.addUser(user.toJson());
    
    return user;
  }

  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final user = findUserByEmail(email);
    
    if (user == null) {
      throw Exception('User not found');
    }

    if (user.password != password) {
      throw Exception('Invalid password');
    }

    // Set current user and login status
    _storageService.saveCurrentUser(user.toJson());
    _storageService.setLoggedIn(true);

    return user;
  }

  Future<void> logout() async {
    _storageService.clearAuthData();
  }

  UserModel? getCurrentUser() {
    final userData = _storageService.getCurrentUser();
    if (userData != null) {
      return UserModel.fromJson(userData);
    }
    return null;
  }

  List<UserModel> getAllUsers() {
    final usersData = _storageService.getUsers();
    return usersData.map((data) => UserModel.fromJson(data)).toList();
  }

  bool isLoggedIn() {
    return _storageService.isLoggedIn();
  }

  bool emailExists(String email) {
    final users = getAllUsers();
    return users.any((user) => user.email.toLowerCase() == email.toLowerCase());
  }

  UserModel? findUserByEmail(String email) {
    final users = getAllUsers();
    try {
      return users.firstWhere(
        (user) => user.email.toLowerCase() == email.toLowerCase(),
      );
    } catch (e) {
      return null;
    }
  }
}