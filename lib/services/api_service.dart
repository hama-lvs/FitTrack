import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // Backend URL Configuration
  // IMPORTANT: Make sure your backend server is running first!
  // 
  // TROUBLESHOOTING:
  // 1. Check your backend port (might not be 8080)
  // 2. For Android emulator, use 10.0.2.2 instead of localhost
  // 3. For physical device, use your computer's IP address
  // 4. Make sure backend listens on 0.0.0.0 (not just 127.0.0.1)
  // 5. Check Windows Firewall settings
  //
  // CONFIGURATION OPTIONS:
  static const String baseUrl = 'http://localhost:8080/api';  // Android Emulator
  // static const String baseUrl = 'http://192.168.1.100:8080/api';  // Physical Device (replace with your IP)
  // static const String baseUrl = 'http://localhost:8080/api';  // iOS Simulator
  
  // Alternative configurations:
  // For iOS simulator: 'http://localhost:8080/api'
  // For physical device: 'http://YOUR_COMPUTER_IP:8080/api'
  // Example: 'http://192.168.1.100:8080/api'

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  Future<Map<String, String>> _getHeaders({bool includeAuth = true}) async {
    final headers = {
      'Content-Type': 'application/json',
    };

    if (includeAuth) {
      final token = await _getToken();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    return headers;
  }

  // Authentication
  Future<Map<String, dynamic>> login(String username, String password) async {
    try {
      print('Attempting login to: $baseUrl/auth/login');
      print('Username: $username');
      
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: await _getHeaders(includeAuth: false),
        body: jsonEncode({
          'username': username,
          'password': password,
        }),
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Connection timeout. Please check if backend server is running on port 8080');
        },
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      } else if (response.statusCode == 401) {
        final errorBody = jsonDecode(response.body);
        throw Exception(errorBody['message'] ?? 'Invalid username or password');
      } else {
        throw Exception('Login failed: ${response.body}');
      }
    } catch (e) {
      if (e.toString().contains('SocketException') || e.toString().contains('timeout')) {
        throw Exception('Cannot connect to server. Make sure backend is running at $baseUrl');
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>> register(Map<String, dynamic> userData) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: await _getHeaders(includeAuth: false),
      body: jsonEncode(userData),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Registration failed: ${response.body}');
    }
  }

  // User
  Future<Map<String, dynamic>> getCurrentUser() async {
    final response = await http.get(
      Uri.parse('$baseUrl/users/profile'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to get user: ${response.body}');
    }
  }

  Future<Map<String, dynamic>> updateUser(Map<String, dynamic> userData) async {
    final response = await http.put(
      Uri.parse('$baseUrl/users/profile'),
      headers: await _getHeaders(),
      body: jsonEncode(userData),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to update user: ${response.body}');
    }
  }

  // Activities
  Future<List<dynamic>> getActivities() async {
    final response = await http.get(
      Uri.parse('$baseUrl/activities'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to get activities: ${response.body}');
    }
  }

  Future<Map<String, dynamic>> createActivity(Map<String, dynamic> activityData) async {
    final response = await http.post(
      Uri.parse('$baseUrl/activities'),
      headers: await _getHeaders(),
      body: jsonEncode(activityData),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to create activity: ${response.body}');
    }
  }

  Future<Map<String, dynamic>> updateActivity(int id, Map<String, dynamic> activityData) async {
    final response = await http.put(
      Uri.parse('$baseUrl/activities/$id'),
      headers: await _getHeaders(),
      body: jsonEncode(activityData),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to update activity: ${response.body}');
    }
  }

  Future<void> deleteActivity(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/activities/$id'),
      headers: await _getHeaders(),
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Failed to delete activity: ${response.body}');
    }
  }

  Future<List<dynamic>> getActivitiesByDateRange(DateTime startDate, DateTime endDate) async {
    final start = startDate.toIso8601String().split('T')[0];
    final end = endDate.toIso8601String().split('T')[0];
    
    final response = await http.get(
      Uri.parse('$baseUrl/activities/date-range?startDate=$start&endDate=$end'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to get activities by date range: ${response.body}');
    }
  }

  Future<List<dynamic>> getActivitiesByType(String activityType) async {
    final response = await http.get(
      Uri.parse('$baseUrl/activities/type/$activityType'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to get activities by type: ${response.body}');
    }
  }

  Future<Map<String, dynamic>> getTotalDurationByDateRange(DateTime startDate, DateTime endDate) async {
    final start = startDate.toIso8601String().split('T')[0];
    final end = endDate.toIso8601String().split('T')[0];
    
    final response = await http.get(
      Uri.parse('$baseUrl/activities/stats/duration?startDate=$start&endDate=$end'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to get total duration: ${response.body}');
    }
  }

  Future<Map<String, dynamic>> getTotalCaloriesBurnedByDateRange(DateTime startDate, DateTime endDate) async {
    final start = startDate.toIso8601String().split('T')[0];
    final end = endDate.toIso8601String().split('T')[0];
    
    final response = await http.get(
      Uri.parse('$baseUrl/activities/stats/calories?startDate=$start&endDate=$end'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to get total calories burned: ${response.body}');
    }
  }

  Future<Map<String, dynamic>> getTotalDistanceByDateRange(DateTime startDate, DateTime endDate) async {
    final start = startDate.toIso8601String().split('T')[0];
    final end = endDate.toIso8601String().split('T')[0];
    
    final response = await http.get(
      Uri.parse('$baseUrl/activities/stats/distance?startDate=$start&endDate=$end'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to get total distance: ${response.body}');
    }
  }

  // Meals
  Future<List<dynamic>> getMeals() async {
    final response = await http.get(
      Uri.parse('$baseUrl/meals'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to get meals: ${response.body}');
    }
  }

  Future<Map<String, dynamic>> createMeal(Map<String, dynamic> mealData) async {
    final response = await http.post(
      Uri.parse('$baseUrl/meals'),
      headers: await _getHeaders(),
      body: jsonEncode(mealData),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to create meal: ${response.body}');
    }
  }

  Future<Map<String, dynamic>> updateMeal(int id, Map<String, dynamic> mealData) async {
    final response = await http.put(
      Uri.parse('$baseUrl/meals/$id'),
      headers: await _getHeaders(),
      body: jsonEncode(mealData),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to update meal: ${response.body}');
    }
  }

  Future<void> deleteMeal(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/meals/$id'),
      headers: await _getHeaders(),
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Failed to delete meal: ${response.body}');
    }
  }

  Future<List<dynamic>> getMealsByDateRange(DateTime startDate, DateTime endDate) async {
    final start = startDate.toIso8601String().split('T')[0];
    final end = endDate.toIso8601String().split('T')[0];
    
    final response = await http.get(
      Uri.parse('$baseUrl/meals/date-range?startDate=$start&endDate=$end'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to get meals by date range: ${response.body}');
    }
  }

  Future<List<dynamic>> getMealsByType(String mealType) async {
    final response = await http.get(
      Uri.parse('$baseUrl/meals/type/$mealType'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to get meals by type: ${response.body}');
    }
  }

  Future<Map<String, dynamic>> getMealCaloriesByDateRange(DateTime startDate, DateTime endDate) async {
    final start = startDate.toIso8601String().split('T')[0];
    final end = endDate.toIso8601String().split('T')[0];
    
    final response = await http.get(
      Uri.parse('$baseUrl/meals/stats/calories?startDate=$start&endDate=$end'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to get meal calories: ${response.body}');
    }
  }

  Future<Map<String, dynamic>> getMealProteinByDateRange(DateTime startDate, DateTime endDate) async {
    final start = startDate.toIso8601String().split('T')[0];
    final end = endDate.toIso8601String().split('T')[0];
    
    final response = await http.get(
      Uri.parse('$baseUrl/meals/stats/protein?startDate=$start&endDate=$end'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to get meal protein: ${response.body}');
    }
  }

  Future<Map<String, dynamic>> getMealCarbsByDateRange(DateTime startDate, DateTime endDate) async {
    final start = startDate.toIso8601String().split('T')[0];
    final end = endDate.toIso8601String().split('T')[0];
    
    final response = await http.get(
      Uri.parse('$baseUrl/meals/stats/carbs?startDate=$start&endDate=$end'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to get meal carbs: ${response.body}');
    }
  }

  Future<Map<String, dynamic>> getMealFatByDateRange(DateTime startDate, DateTime endDate) async {
    final start = startDate.toIso8601String().split('T')[0];
    final end = endDate.toIso8601String().split('T')[0];
    
    final response = await http.get(
      Uri.parse('$baseUrl/meals/stats/fat?startDate=$start&endDate=$end'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to get meal fat: ${response.body}');
    }
  }

  // Food Operations
  Future<List<dynamic>> getAllFoods() async {
    final response = await http.get(
      Uri.parse('$baseUrl/public/foods'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to get foods: ${response.body}');
    }
  }

  Future<List<dynamic>> searchFoods(String name) async {
    final response = await http.get(
      Uri.parse('$baseUrl/public/foods/search?name=$name'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to search foods: ${response.body}');
    }
  }

  Future<List<dynamic>> getFoodsByCategory(String category) async {
    final response = await http.get(
      Uri.parse('$baseUrl/public/foods/category/$category'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to get foods by category: ${response.body}');
    }
  }

  Future<Map<String, dynamic>> getFoodByBarcode(String barcode) async {
    final response = await http.get(
      Uri.parse('$baseUrl/public/foods/barcode/$barcode'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to get food by barcode: ${response.body}');
    }
  }

  Future<List<dynamic>> getFoodsByBrand(String brand) async {
    final response = await http.get(
      Uri.parse('$baseUrl/public/foods/brand/$brand'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to get foods by brand: ${response.body}');
    }
  }

  Future<List<dynamic>> getFoodsByCaloriesRange(int minCalories, int maxCalories) async {
    final response = await http.get(
      Uri.parse('$baseUrl/public/foods/calories-range?minCalories=$minCalories&maxCalories=$maxCalories'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to get foods by calories range: ${response.body}');
    }
  }

  Future<List<dynamic>> getHighProteinFoods(int minProtein) async {
    final response = await http.get(
      Uri.parse('$baseUrl/public/foods/high-protein?minProtein=$minProtein'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to get high protein foods: ${response.body}');
    }
  }

  Future<Map<String, dynamic>> getFoodById(int id) async {
    final response = await http.get(
      Uri.parse('$baseUrl/public/foods/$id'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to get food: ${response.body}');
    }
  }

  // Goals
  Future<List<dynamic>> getGoals() async {
    final response = await http.get(
      Uri.parse('$baseUrl/goals'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to get goals: ${response.body}');
    }
  }

  Future<Map<String, dynamic>> createGoal(Map<String, dynamic> goalData) async {
    final response = await http.post(
      Uri.parse('$baseUrl/goals'),
      headers: await _getHeaders(),
      body: jsonEncode(goalData),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to create goal: ${response.body}');
    }
  }

  Future<Map<String, dynamic>> updateGoalProgress(int id, double progress) async {
    final response = await http.put(
      Uri.parse('$baseUrl/goals/$id/progress'),
      headers: await _getHeaders(),
      body: jsonEncode({'newValue': progress}),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to update goal progress: ${response.body}');
    }
  }

  Future<Map<String, dynamic>> updateGoal(int id, Map<String, dynamic> goalData) async {
    final response = await http.put(
      Uri.parse('$baseUrl/goals/$id'),
      headers: await _getHeaders(),
      body: jsonEncode(goalData),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to update goal: ${response.body}');
    }
  }

  Future<void> deleteGoal(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/goals/$id'),
      headers: await _getHeaders(),
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Failed to delete goal: ${response.body}');
    }
  }

  Future<List<dynamic>> getActiveGoals() async {
    final response = await http.get(
      Uri.parse('$baseUrl/goals/active'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to get active goals: ${response.body}');
    }
  }

  Future<List<dynamic>> getCompletedGoals() async {
    final response = await http.get(
      Uri.parse('$baseUrl/goals/completed'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to get completed goals: ${response.body}');
    }
  }

  Future<List<dynamic>> getGoalsByType(String goalType) async {
    final response = await http.get(
      Uri.parse('$baseUrl/goals/type/$goalType'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to get goals by type: ${response.body}');
    }
  }

  Future<List<dynamic>> getUpcomingGoals(int daysAhead) async {
    final response = await http.get(
      Uri.parse('$baseUrl/goals/upcoming?daysAhead=$daysAhead'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to get upcoming goals: ${response.body}');
    }
  }

  // Admin APIs
  Future<List<dynamic>> getAllUsers() async {
    final response = await http.get(
      Uri.parse('$baseUrl/users/admin'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to get users: ${response.body}');
    }
  }

  Future<void> deleteUser(int userId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/users/admin/$userId'),
      headers: await _getHeaders(),
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Failed to delete user: ${response.body}');
    }
  }

  Future<List<dynamic>> getActiveUsers() async {
    final response = await http.get(
      Uri.parse('$baseUrl/users/admin/active'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to get active users: ${response.body}');
    }
  }

  Future<Map<String, dynamic>> getActiveUserCount() async {
    final response = await http.get(
      Uri.parse('$baseUrl/users/admin/count'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to get active user count: ${response.body}');
    }
  }

  // Admin Food Management
  Future<List<dynamic>> getAdminFoods() async {
    final response = await http.get(
      Uri.parse('$baseUrl/admin/foods'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to get admin foods: ${response.body}');
    }
  }

  Future<Map<String, dynamic>> createFood(Map<String, dynamic> foodData) async {
    final response = await http.post(
      Uri.parse('$baseUrl/admin/foods'),
      headers: await _getHeaders(),
      body: jsonEncode(foodData),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to create food: ${response.body}');
    }
  }

  Future<Map<String, dynamic>> updateFood(int id, Map<String, dynamic> foodData) async {
    final response = await http.put(
      Uri.parse('$baseUrl/admin/foods/$id'),
      headers: await _getHeaders(),
      body: jsonEncode(foodData),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to update food: ${response.body}');
    }
  }

  Future<void> deleteFood(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/admin/foods/$id'),
      headers: await _getHeaders(),
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Failed to delete food: ${response.body}');
    }
  }
}

