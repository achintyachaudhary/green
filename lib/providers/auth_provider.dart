import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../services/auth_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  User? _user;

  User? get user => _user;
  bool get isAuthenticated => _user != null;

  Future<void> checkAuthStatus() async {
    try {
      final isLoggedIn = await _authService.isLoggedIn();
      if (isLoggedIn) {
        _user = _authService.currentUser;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error checking auth status: $e');
      // Don't throw, just leave user as null
    }
  }

  Future<bool> login(String email, String password) async {
    final success = await _authService.login(email, password);
    if (success) {
      _user = _authService.currentUser;
      notifyListeners();
    }
    return success;
  }

  Future<bool> register(String username, String email, String password) async {
    final success = await _authService.register(username, email, password);
    if (success) {
      _user = _authService.currentUser;
      notifyListeners();
    }
    return success;
  }

  Future<void> logout() async {
    await _authService.logout();
    _user = null;
    notifyListeners();
  }
}

