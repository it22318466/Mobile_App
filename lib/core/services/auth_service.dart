import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String _isLoggedInKey = 'is_logged_in';
  static const String _usernameKey = 'username';
  static const String _emailKey = 'email';

  Future<bool> login(String email, String password) async {
    // Simulate API call - in production, this would call your backend
    await Future.delayed(const Duration(seconds: 1));
    
    // For demo purposes, accept any email/password
    // In production, validate against your backend
    if (email.isNotEmpty && password.isNotEmpty) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_isLoggedInKey, true);
      await prefs.setString(_emailKey, email);
      await prefs.setString(_usernameKey, email.split('@')[0]);
      return true;
    }
    return false;
  }

  Future<bool> register(String username, String email, String password) async {
    // Simulate API call - in production, this would call your backend
    await Future.delayed(const Duration(seconds: 1));
    
    // For demo purposes, accept any valid input
    if (username.isNotEmpty && email.isNotEmpty && password.length >= 6) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_isLoggedInKey, true);
      await prefs.setString(_emailKey, email);
      await prefs.setString(_usernameKey, username);
      return true;
    }
    return false;
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_isLoggedInKey) ?? false;
  }

  Future<String?> getUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_usernameKey);
  }

  Future<String?> getEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_emailKey);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_isLoggedInKey);
    await prefs.remove(_usernameKey);
    await prefs.remove(_emailKey);
  }
}

