import 'package:shared_preferences/shared_preferences.dart';
import 'api_service.dart';
import '../models/user.dart';

class AuthService {
  final ApiService _apiService = ApiService();

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token') != null;
  }

  Future<User?> login(String username, String password) async {
    try {
      final response = await _apiService.login(username, password);
      
      // Spring Boot backend returns: { accessToken, tokenType, user }
      final token = response['accessToken'];
      final userData = response['user'];

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', token);
      await prefs.setInt('user_id', userData['id']);

      return User.fromJson(userData);
    } catch (e) {
      rethrow;
    }
  }

  Future<User?> register(Map<String, dynamic> userData) async {
    try {
      final response = await _apiService.register(userData);
      
      // Spring Boot register returns: { message, user } (no token on register)
      // User needs to login after registration
      final user = response['user'];

      return User.fromJson(user);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user_id');
  }

  Future<bool> isAdmin() async {
    try {
      final user = await getCurrentUser();
      return user?.isAdmin ?? false;
    } catch (e) {
      return false;
    }
  }

  Future<User?> getCurrentUser() async {
    try {
      final response = await _apiService.getCurrentUser();
      return User.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  Future<int?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('user_id');
  }
}
