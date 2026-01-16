import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import 'database_service.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  User? _currentUser;
  final DatabaseService _dbService = DatabaseService();

  User? get currentUser => _currentUser;

  Future<bool> isLoggedIn() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('current_user_id');
      if (userId != null) {
        _currentUser = await _dbService.getUser(userId);
        return _currentUser != null;
      }
      return false;
    } catch (e) {
      debugPrint('Error checking login status: $e');
      return false;
    }
  }

  Future<bool> login(String email, String password) async {
    try {
      // For demo purposes, we'll create a user if they don't exist
      // In production, this would authenticate with a backend
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('user_${email}');
      
      User? user;
      if (userId != null) {
        user = await _dbService.getUser(userId);
      }
      
      if (user == null) {
        // Create new user for demo
        user = User(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          username: email.split('@')[0],
          email: email,
          createdAt: DateTime.now(),
        );
        await _dbService.insertUser(user);
        await prefs.setString('user_${email}', user.id);
      }

      _currentUser = user;
      await prefs.setString('current_user_id', user.id);
      return true;
    } catch (e) {
      debugPrint('Error during login: $e');
      return false;
    }
  }

  Future<bool> register(String username, String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final existingUserId = prefs.getString('user_${email}');
    
    if (existingUserId != null) {
      return false; // User already exists
    }

    final user = User(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      username: username,
      email: email,
      createdAt: DateTime.now(),
    );

    await _dbService.insertUser(user);
    await prefs.setString('user_${email}', user.id);
    _currentUser = user;
    await prefs.setString('current_user_id', user.id);
    return true;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('current_user_id');
    _currentUser = null;
  }
}

