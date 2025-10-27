import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../models/activity.dart';
import 'package:intl/intl.dart';
import '../activities/add_activity_screen.dart';

class FitnessScreen extends StatefulWidget {
  const FitnessScreen({super.key});

  @override
  State<FitnessScreen> createState() => _FitnessScreenState();
}

class _FitnessScreenState extends State<FitnessScreen> {
  final ApiService _apiService = ApiService();
  bool _isLoading = true;
  List<Activity> _activities = [];
  
  // Weekly stats
  int _weeklyWorkouts = 0;
  int _weeklyMinutes = 0;
  double _weeklyCalories = 0;

  @override
  void initState() {
    super.initState();
    _loadFitnessData();
  }

  Future<void> _loadFitnessData() async {
    setState(() => _isLoading = true);
    try {
      // Get activities for the last 7 days
      final now = DateTime.now();
      final weekAgo = now.subtract(const Duration(days: 7));
      
      final activities = await _apiService.getActivitiesByDateRange(weekAgo, now);
      final activityList = activities.map((json) => Activity.fromJson(json)).toList()
        ..sort((a, b) => b.activityDate.compareTo(a.activityDate));

      // Calculate weekly stats
      int workouts = activityList.length;
      int minutes = 0;
      double calories = 0;

      for (var activity in activityList) {
        minutes += activity.duration ?? 0;
        calories += activity.caloriesBurned ?? 0;
      }

      setState(() {
        _activities = activityList;
        _weeklyWorkouts = workouts;
        _weeklyMinutes = minutes;
        _weeklyCalories = calories;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading fitness data: $e')),
        );
      }
    }
  }

  Future<void> _navigateToAddWorkout() async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const AddActivityScreen()),
    );
    if (result == true) {
      _loadFitnessData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fitness'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _navigateToAddWorkout,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadFitnessData,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildWorkoutSummary(),
                    const SizedBox(height: 20),
                    _buildWorkoutCategories(),
                    const SizedBox(height: 20),
                    _buildRecentWorkouts(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildWorkoutSummary() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              'Weekly Progress',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildSummaryItem('Workouts', _weeklyWorkouts.toString(), Icons.fitness_center),
                _buildSummaryItem('Minutes', _weeklyMinutes.toString(), Icons.timer),
                _buildSummaryItem(
                  'Calories',
                  _weeklyCalories.toStringAsFixed(0),
                  Icons.local_fire_department
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 24, color: Colors.blue),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildWorkoutCategories() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Workout Categories',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 16.0,
          mainAxisSpacing: 16.0,
          children: [
            _buildCategoryCard('Cardio', Icons.directions_run, Colors.red),
            _buildCategoryCard('Strength', Icons.fitness_center, Colors.blue),
            _buildCategoryCard('Yoga', Icons.self_improvement, Colors.purple),
            _buildCategoryCard('Stretching', Icons.accessibility_new, Colors.green),
          ],
        ),
      ],
    );
  }

  Widget _buildCategoryCard(String title, IconData icon, Color color) {
    return Card(
      child: InkWell(
        onTap: () async {
          final activities = await _apiService.getActivitiesByType(title.toUpperCase());
          if (mounted) {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => Scaffold(
                  appBar: AppBar(
                    title: Text('$title Workouts'),
                    centerTitle: true,
                  ),
                  body: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: activities.length,
                    itemBuilder: (context, index) {
                      final activity = Activity.fromJson(activities[index]);
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: color.withOpacity(0.2),
                            child: Icon(icon, color: color),
                          ),
                          title: Text(activity.activityName),
                          subtitle: Text(
                            '${activity.duration ?? 0} minutes • ${activity.caloriesBurned?.toStringAsFixed(0) ?? 0} calories',
                          ),
                          trailing: Text(
                            DateFormat('MMM dd').format(activity.activityDate),
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            );
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 40,
                color: color,
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecentWorkouts() {
    if (_activities.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Column(
            children: [
              Icon(
                Icons.fitness_center,
                size: 48,
                color: Colors.grey,
              ),
              SizedBox(height: 16),
              Text(
                'No workouts yet',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Start tracking your fitness journey today!',
                style: TextStyle(
                  color: Colors.grey,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Recent Workouts',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _activities.length > 3 ? 3 : _activities.length,
          itemBuilder: (context, index) {
            final activity = _activities[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 8.0),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.blue[100],
                  child: const Icon(Icons.fitness_center, color: Colors.blue),
                ),
                title: Text(activity.activityName),
                subtitle: Text(
                  '${activity.duration ?? 0} minutes • ${activity.caloriesBurned?.toStringAsFixed(0) ?? 0} calories',
                  style: TextStyle(color: Colors.grey[600]),
                ),
                trailing: Text(
                  DateFormat('MMM dd').format(activity.activityDate),
                  style: TextStyle(color: Colors.grey[600]),
                ),
                onTap: () {
                  // TODO: Navigate to workout details
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Workout details coming soon!')),
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }
}