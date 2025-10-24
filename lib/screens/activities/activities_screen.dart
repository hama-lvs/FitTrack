import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../../models/activity.dart';

class ActivitiesScreen extends StatefulWidget {
  const ActivitiesScreen({super.key});

  @override
  State<ActivitiesScreen> createState() => _ActivitiesScreenState();
}

class _ActivitiesScreenState extends State<ActivitiesScreen> {
  final ApiService _apiService = ApiService();
  final AuthService _authService = AuthService();
  final _formKey = GlobalKey<FormState>();
  
  List<Activity> _activities = [];
  bool _isLoading = true;
  bool _showForm = false;
  bool _isEditing = false;
  Activity? _editingActivity;
  
  // Stats
  int _totalActivities = 0;
  double _totalCalories = 0;
  int _totalDuration = 0;
  double _totalDistance = 0;
  
  // Form controllers
  final _activityNameController = TextEditingController();
  final _durationController = TextEditingController();
  final _caloriesController = TextEditingController();
  final _distanceController = TextEditingController();
  final _stepsController = TextEditingController();
  final _heartRateAvgController = TextEditingController();
  final _notesController = TextEditingController();
  
  String _selectedActivityType = 'RUNNING';
  DateTime _selectedDate = DateTime.now();
  
  final List<String> _activityTypes = [
    'RUNNING',
    'CYCLING',
    'SWIMMING',
    'WALKING',
    'GYM',
    'YOGA',
    'SPORTS',
    'OTHER'
  ];

  @override
  void initState() {
    super.initState();
    _loadActivities();
  }

  @override
  void dispose() {
    _activityNameController.dispose();
    _durationController.dispose();
    _caloriesController.dispose();
    _distanceController.dispose();
    _stepsController.dispose();
    _heartRateAvgController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadActivities() async {
    setState(() => _isLoading = true);

    try {
      final activities = await _apiService.getActivities();
      final activityList = activities
          .map((json) => Activity.fromJson(json))
          .toList()
        ..sort((a, b) => b.activityDate.compareTo(a.activityDate));
      
      // Calculate stats
      int totalAct = activityList.length;
      double totalCal = 0;
      int totalDur = 0;
      double totalDist = 0;
      
      for (var activity in activityList) {
        totalCal += activity.caloriesBurned ?? 0;
        totalDur += activity.duration ?? 0;
        totalDist += activity.distance ?? 0;
      }
      
      setState(() {
        _activities = activityList;
        _totalActivities = totalAct;
        _totalCalories = totalCal;
        _totalDuration = totalDur;
        _totalDistance = totalDist;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading activities: $e')),
        );
      }
    }
  }

  void _toggleForm() {
    setState(() {
      _showForm = !_showForm;
      if (!_showForm) {
        _clearForm();
      }
    });
  }

  void _clearForm() {
    _activityNameController.clear();
    _durationController.clear();
    _caloriesController.clear();
    _distanceController.clear();
    _stepsController.clear();
    _heartRateAvgController.clear();
    _notesController.clear();
    _selectedActivityType = 'RUNNING';
    _selectedDate = DateTime.now();
    _isEditing = false;
    _editingActivity = null;
  }

  void _editActivity(Activity activity) {
    setState(() {
      _isEditing = true;
      _editingActivity = activity;
      _showForm = true;
      _activityNameController.text = activity.activityName;
      _selectedActivityType = activity.activityType;
      _durationController.text = activity.duration?.toString() ?? '';
      _caloriesController.text = activity.caloriesBurned?.toString() ?? '';
      _distanceController.text = activity.distance?.toString() ?? '';
      _stepsController.text = '';
      _heartRateAvgController.text = '';
      _notesController.text = activity.notes ?? '';
      _selectedDate = activity.startTime;
    });
  }

  Future<void> _saveActivity() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final activityData = {
        'activityName': _activityNameController.text,
        'activityType': _selectedActivityType,
        'duration': int.tryParse(_durationController.text),
        'caloriesBurned': double.tryParse(_caloriesController.text),
        'distance': _distanceController.text.isNotEmpty 
            ? double.tryParse(_distanceController.text) 
            : null,
        'steps': _stepsController.text.isNotEmpty 
            ? int.tryParse(_stepsController.text) 
            : null,
        'heartRateAvg': _heartRateAvgController.text.isNotEmpty 
            ? int.tryParse(_heartRateAvgController.text) 
            : null,
        'notes': _notesController.text.isNotEmpty ? _notesController.text : null,
        'startTime': _selectedDate.toIso8601String().split('T')[0],
      };

      if (_isEditing && _editingActivity != null) {
        await _apiService.updateActivity(_editingActivity!.id!, activityData);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Activity updated successfully')),
          );
        }
      } else {
        await _apiService.createActivity(activityData);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Activity created successfully')),
          );
        }
      }

      _toggleForm();
      _loadActivities();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving activity: $e')),
        );
      }
    }
  }

  Future<void> _deleteActivity(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Activity'),
        content: const Text('Are you sure you want to delete this activity?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _apiService.deleteActivity(id);
        _loadActivities();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Activity deleted successfully')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error deleting activity: $e')),
          );
        }
      }
    }
  }

  String _formatDuration(int? minutes) {
    if (minutes == null) return 'N/A';
    if (minutes < 60) return '${minutes}min';
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    return '${hours}h ${mins}min';
  }

  String _formatDistance(double? meters) {
    if (meters == null) return 'N/A';
    if (meters < 1000) return '${meters.toStringAsFixed(0)}m';
    return '${(meters / 1000).toStringAsFixed(2)}km';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('💪 My Fitness Activities'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: _loadActivities,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Container(
                color: Colors.blue.shade700,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Track your workouts and monitor your progress',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _toggleForm,
                        icon: Icon(_showForm ? Icons.close : Icons.add),
                        label: Text(_showForm ? 'Cancel' : '+ Log Activity'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.blue.shade700,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Stats Grid
              Padding(
                padding: const EdgeInsets.all(16),
                child: GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1.5,
                  children: [
                    _buildStatCard('🏃', _totalActivities.toString(), 'Workouts Logged', Colors.blue),
                    _buildStatCard('🔥', _totalCalories.toStringAsFixed(0), 'Calories Burned', Colors.orange),
                    _buildStatCard('⏱️', _formatDuration(_totalDuration), 'Total Time', Colors.purple),
                    _buildStatCard('📍', _formatDistance(_totalDistance), 'Distance Covered', Colors.green),
                  ],
                ),
              ),

              // Activity Form
              if (_showForm) _buildActivityForm(),

              // Loading
              if (_isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: CircularProgressIndicator(),
                  ),
                ),

              // Empty State
              if (!_isLoading && _activities.isEmpty && !_showForm)
                _buildEmptyState(),

              // Activities List
              if (!_isLoading && _activities.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: _activities.map((activity) => _buildActivityCard(activity)).toList(),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String emoji, String value, String label, Color color) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 32)),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityForm() {
    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _isEditing ? 'Edit Your Activity' : 'Log a New Activity',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _isEditing ? 'Update your workout details' : 'Record your workout session',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 24),
              
              // Activity Name
              TextFormField(
                controller: _activityNameController,
                decoration: InputDecoration(
                  labelText: 'Activity Name',
                  hintText: 'e.g., Morning Run, Gym Session',
                  prefixIcon: const Icon(Icons.fitness_center),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                validator: (value) => value?.isEmpty ?? true ? 'Please enter activity name' : null,
              ),
              const SizedBox(height: 16),
              
              // Activity Type
              DropdownButtonFormField<String>(
                value: _selectedActivityType,
                decoration: InputDecoration(
                  labelText: 'Activity Type',
                  prefixIcon: const Icon(Icons.category),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                items: _activityTypes.map((type) {
                  return DropdownMenuItem(value: type, child: Text(type));
                }).toList(),
                onChanged: (value) => setState(() => _selectedActivityType = value!),
              ),
              const SizedBox(height: 16),
              
              // Date
              InkWell(
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: _selectedDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now(),
                  );
                  if (date != null) {
                    setState(() => _selectedDate = date);
                  }
                },
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Start Time',
                    prefixIcon: const Icon(Icons.calendar_today),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(DateFormat('yyyy-MM-dd').format(_selectedDate)),
                ),
              ),
              const SizedBox(height: 16),
              
              // Duration & Calories
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _durationController,
                      decoration: InputDecoration(
                        labelText: 'Duration',
                        suffixText: 'min',
                        prefixIcon: const Icon(Icons.timer),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _caloriesController,
                      decoration: InputDecoration(
                        labelText: 'Calories',
                        suffixText: 'cal',
                        prefixIcon: const Icon(Icons.local_fire_department),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              
              // Distance & Steps
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _distanceController,
                      decoration: InputDecoration(
                        labelText: 'Distance',
                        suffixText: 'm',
                        prefixIcon: const Icon(Icons.straighten),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _stepsController,
                      decoration: InputDecoration(
                        labelText: 'Steps',
                        prefixIcon: const Icon(Icons.directions_walk),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              
              // Heart Rate
              TextFormField(
                controller: _heartRateAvgController,
                decoration: InputDecoration(
                  labelText: 'Avg Heart Rate',
                  suffixText: 'bpm',
                  prefixIcon: const Icon(Icons.favorite),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              
              // Notes
              TextFormField(
                controller: _notesController,
                decoration: InputDecoration(
                  labelText: 'Notes (Optional)',
                  hintText: 'How did you feel? Any achievements?',
                  prefixIcon: const Icon(Icons.note),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              
              // Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _toggleForm,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _saveActivity,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue.shade700,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: Text(_isEditing ? 'Update' : 'Create'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🏋️', style: TextStyle(fontSize: 80)),
            const SizedBox(height: 16),
            const Text(
              'No Activities Yet',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Start logging your workouts to track your fitness progress!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _toggleForm,
              icon: const Icon(Icons.add),
              label: const Text('Log Your First Activity'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade700,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityCard(Activity activity) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        activity.activityName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${activity.activityType} • ${DateFormat('MMM dd, yyyy').format(activity.activityDate)}',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                if (activity.duration != null)
                  _buildStatItem('Duration', _formatDuration(activity.duration)),
                if (activity.caloriesBurned != null)
                  _buildStatItem('Calories', '${activity.caloriesBurned!.toStringAsFixed(0)} cal'),
                if (activity.distance != null)
                  _buildStatItem('Distance', _formatDistance(activity.distance)),
              ],
            ),
            if (activity.notes != null && activity.notes!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                activity.notes!,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade700,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _editActivity(activity),
                    icon: const Icon(Icons.edit, size: 18),
                    label: const Text('Edit'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.blue.shade700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _deleteActivity(activity.id!),
                    icon: const Icon(Icons.delete, size: 18),
                    label: const Text('Delete'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$label: ',
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey.shade600,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
