import 'dart:async';
import 'dart:convert';

import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'task_model.dart';
import 'services/notification_service.dart';
import 'services/task_rescheduler.dart';
import 'services/weather_service.dart';
import 'navigation/app_routes.dart';
import 'config/app_config.dart';

class TaskService {
  static final TaskService _instance = TaskService._internal();

  factory TaskService() {
    return _instance;
  }

  TaskService._internal();

  final TaskRescheduler _rescheduler = TaskRescheduler();
  final WeatherService _weatherService = WeatherService();

  final Map<String, List<Task>> _userTasks = {};
  final StreamController<List<Task>> _tasksController =
      StreamController<List<Task>>.broadcast();

  Stream<List<Task>> get tasksStream => _tasksController.stream;

  List<Task> getTasks(String userId) {
    return _userTasks[userId] ?? [];
  }

  Future<void> loadUserTasks(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'tasks_$userId';
    final jsonString = prefs.getString(key);

    if (jsonString != null && jsonString.isNotEmpty) {
      try {
        final decoded = json.decode(jsonString) as List<dynamic>;
        _userTasks[userId] = decoded
            .map((item) => Task.fromMap(Map<String, dynamic>.from(item)))
            .toList();
      } catch (_) {
        _userTasks[userId] = [];
      }
    } else {
      _userTasks[userId] = [];
    }

    _tasksController.add(getTasks(userId));
  }

  Future<void> _saveUserTasks(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'tasks_$userId';
    final tasks = getTasks(userId);
    final encoded = json.encode(tasks.map((task) => task.toMap()).toList());
    await prefs.setString(key, encoded);
  }

  List<Task> getPendingTasks(String userId) {
    return getTasks(userId).where((task) => task.status == 0).toList();
  }

  List<Task> getCompletedTasks(String userId) {
    return getTasks(userId).where((task) => task.status == 2).toList();
  }

  List<Task> getTasksByPriority(String userId, TaskPriority priority) {
    return getTasks(userId).where((task) => task.priority == priority).toList();
  }

  Future<Task?> addTask(String userId, Task task,
      {List<ExamPeriod> examPeriods = const []}) async {
    await Future.delayed(Duration(milliseconds: 300));

    if (!_userTasks.containsKey(userId)) {
      _userTasks[userId] = [];
    }

    final nextId = (_userTasks[userId]!.isEmpty
            ? 0
            : _userTasks[userId]!
                .map((t) => t.id ?? 0)
                .reduce((a, b) => a > b ? a : b)) +
        1;

    final newTask = Task(
      id: nextId,
      title: task.title,
      description: task.description,
      scheduledDate: task.scheduledDate,
      deadline: task.deadline,
      status: task.status,
      priority: task.priority,
      estimatedHours: task.estimatedHours,
      completionPercentage: task.completionPercentage,
      wasRescheduled: task.wasRescheduled,
      originalScheduledDate: task.originalScheduledDate,
      rescheduleHistory: task.rescheduleHistory,
    );

    _userTasks[userId]!.add(newTask);

    // Smart auto-rescheduling based on weather and exams.
    await _applySmartRescheduling(userId, examPeriods);

    _tasksController.add(getTasks(userId));
    await _saveUserTasks(userId);

    await _scheduleTaskNotifications(newTask);

    return newTask;
  }

  Future<void> _applySmartRescheduling(
      String userId, List<ExamPeriod> examPeriods) async {
    final tasksList = getTasks(userId);
    final recommendations =
        _rescheduler.generateRecommendations(tasksList, examPeriods);

    for (var rec in recommendations) {
      if (rec.shouldReschedule) {
        _rescheduler.applyRecommendation(rec.task, rec.recommendedDate);
        final taskIndex =
            _userTasks[userId]!.indexWhere((task) => task.id == rec.task.id);
        if (taskIndex != -1) {
          _userTasks[userId]![taskIndex] = rec.task;
        }

        try {
          final prefs = await SharedPreferences.getInstance();
          final enabled =
              prefs.getBool(AppConstants.prefNotificationsEnabled) ?? true;
          if (enabled) {
            final formattedDate =
                DateFormat('MMM dd, yyyy').format(rec.recommendedDate);

            NotificationService().showNotification(
              (rec.task.id ?? 0) + 3000,
              'Task Auto-Rescheduled',
              '"${rec.task.title}" moved to $formattedDate to avoid conflicts.',
              payload: AppRoutes.tasks,
            );
          }
        } catch (e) {
          // ignore notification errors
        }
      }
    }

    _tasksController.add(getTasks(userId));
  }

  Future<void> _scheduleTaskNotifications(Task task) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final enabled =
          prefs.getBool(AppConstants.prefNotificationsEnabled) ?? true;
      if (!enabled) return;

      final reminderTime = task.deadline.subtract(Duration(hours: 1));
      if (reminderTime.isAfter(DateTime.now())) {
        NotificationService().scheduleNotification(
          (task.id ?? 0) + 1000,
          'Upcoming Task',
          '"${task.title}" is due at ${task.deadline.hour.toString().padLeft(2, '0')}:${task.deadline.minute.toString().padLeft(2, '0')}',
          reminderTime,
          payload: AppRoutes.tasks,
        );
      } else {
        NotificationService().showNotification(
          (task.id ?? 0) + 1000,
          'Task due soon',
          '"${task.title}" deadline has passed or is imminent',
          payload: AppRoutes.tasks,
        );
      }
    } catch (e) {
      // ignore notification errors
    }
  }

  Future<bool> updateTask(String userId, Task updatedTask,
      {List<ExamPeriod> examPeriods = const []}) async {
    await Future.delayed(Duration(milliseconds: 300));

    if (!_userTasks.containsKey(userId)) return false;

    final index =
        _userTasks[userId]!.indexWhere((task) => task.id == updatedTask.id);
    if (index == -1) return false;

    _userTasks[userId]![index] = updatedTask;
    await _applySmartRescheduling(userId, examPeriods);
    _tasksController.add(getTasks(userId));
    await _saveUserTasks(userId);
    return true;
  }

  Future<bool> deleteTask(String userId, int taskId) async {
    await Future.delayed(Duration(milliseconds: 300));

    if (!_userTasks.containsKey(userId)) return false;

    final initialLength = _userTasks[userId]!.length;
    _userTasks[userId]!.removeWhere((task) => task.id == taskId);

    if (_userTasks[userId]!.length < initialLength) {
      _tasksController.add(getTasks(userId));
      await _saveUserTasks(userId);
      return true;
    }
    return false;
  }

  Future<bool> toggleTaskCompletion(String userId, int taskId) async {
    await Future.delayed(Duration(milliseconds: 300));

    if (!_userTasks.containsKey(userId)) return false;

    final taskIndex = _userTasks[userId]!.indexWhere((t) => t.id == taskId);

    if (taskIndex == -1) return false;

    final task = _userTasks[userId]![taskIndex];
    final isCompleting = task.status != 2;
    final updatedTask = Task(
      id: task.id,
      title: task.title,
      description: task.description,
      scheduledDate: task.scheduledDate,
      deadline: task.deadline,
      status: task.status == 2 ? 0 : 2,
      priority: task.priority,
      estimatedHours: task.estimatedHours,
      completionPercentage: task.status == 2 ? 0.0 : 1.0,
      wasRescheduled: task.wasRescheduled,
      originalScheduledDate: task.originalScheduledDate,
    );

    _userTasks[userId]![taskIndex] = updatedTask;
    _tasksController.add(getTasks(userId));
    await _saveUserTasks(userId);

    // Show notification when task is completed
    if (isCompleting) {
      try {
        final prefs = await SharedPreferences.getInstance();
        final enabled =
            prefs.getBool(AppConstants.prefNotificationsEnabled) ?? true;
        if (enabled) {
          NotificationService().showNotification(
            (task.id ?? 0) + 2000,
            'Task Completed! 🎉',
            'Great job! "${task.title}" has been marked as completed.',
            payload: AppRoutes.tasks,
          );
        }
      } catch (e) {
        // ignore notification errors
      }
    }

    return true;
  }

  int getCompletionPercentage(String userId) {
    final tasks = getTasks(userId);
    if (tasks.isEmpty) return 0;
    final completed = getCompletedTasks(userId).length;
    return ((completed / tasks.length) * 100).toInt();
  }

  int getTotalHoursToday(String userId) {
    final tasks = getTasks(userId);
    final today = DateTime.now();
    return tasks
        .where((task) =>
            task.deadline.year == today.year &&
            task.deadline.month == today.month &&
            task.deadline.day == today.day)
        .fold(0, (sum, task) => sum + task.estimatedHours.toInt());
  }

  void clearUserData(String userId) {
    _userTasks.remove(userId);
    _tasksController.add([]);
  }

  void dispose() {
    _tasksController.close();
  }
}
