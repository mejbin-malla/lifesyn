import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../auth_service.dart';
import '../task_service.dart';
import '../task_model.dart';
import '../config/app_config.dart';

/// Global app state managed using ChangeNotifier
class AppState extends ChangeNotifier {
  // Services
  late final AuthService _authService;
  late final TaskService _taskService;

  // Auth State
  UserProfile? _currentUser;
  bool _isAuthLoading = false;
  String? _authError;

  // Task State
  List<Task> _allTasks = [];
  Task? _selectedTask;
  bool _isTaskLoading = false;
  String? _taskError;

  // UI State
  String _searchQuery = '';
  TaskPriority? _priorityFilter;
  int? _statusFilter;
  String _sortBy = 'deadline'; // deadline, priority, created
  bool _isDarkMode = false;
  bool _isGlobalLoading = false;
  String? _globalErrorMessage;
  String? _globalSuccessMessage;

  // Getters
  UserProfile? get currentUser => _currentUser;
  bool get isAuthLoading => _isAuthLoading;
  String? get authError => _authError;

  List<Task> get allTasks => _allTasks;
  List<Task> get pendingTasks => _allTasks.where((t) => t.status == 0).toList();
  List<Task> get completedTasks =>
      _allTasks.where((t) => t.status == 2).toList();
  List<Task> get filteredTasks => _getFilteredAndSearchedTasks();
  Task? get selectedTask => _selectedTask;
  bool get isTaskLoading => _isTaskLoading;
  String? get taskError => _taskError;

  String get searchQuery => _searchQuery;
  TaskPriority? get priorityFilter => _priorityFilter;
  int? get statusFilter => _statusFilter;
  String get sortBy => _sortBy;
  bool get isDarkMode => _isDarkMode;
  bool get isGlobalLoading => _isGlobalLoading;
  String? get globalErrorMessage => _globalErrorMessage;
  String? get globalSuccessMessage => _globalSuccessMessage;

  // Computed properties
  int get completionPercentage {
    if (_allTasks.isEmpty) return 0;
    final completed = completedTasks.length;
    return ((completed / _allTasks.length) * 100).toInt();
  }

  int get pendingTaskCount => pendingTasks.length;
  int get completedTaskCount => completedTasks.length;
  int get totalTaskCount => _allTasks.length;

  // Initialize
  void initialize(AuthService authService, TaskService taskService) {
    _authService = authService;
    _taskService = taskService;

    _loadLocalPreferences();

    // Listen to auth state changes
    _authService.authStateChanges.listen((user) {
      _currentUser = user;
      if (user != null) {
        _loadTasks(user.uid);
      } else {
        _allTasks.clear();
        _selectedTask = null;
      }
      _isAuthLoading = false;
      notifyListeners();
    });

    // Listen to task changes
    _taskService.tasksStream.listen((tasks) {
      _allTasks = tasks;
      _isTaskLoading = false;
      notifyListeners();
    });
  }

  // ==================== AUTH METHODS ====================

  Future<bool> login(String email, String password) async {
    _isAuthLoading = true;
    _authError = null;
    notifyListeners();

    try {
      final (success, error) =
          await _authService.loginWithEmail(email, password);
      if (!success) {
        _authError = error;
        _isAuthLoading = false;
        notifyListeners();
        return false;
      }
      return true;
    } catch (e) {
      _authError = 'Login failed: $e';
      _isAuthLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(
      String email, String password, String displayName) async {
    _isAuthLoading = true;
    _authError = null;
    notifyListeners();

    try {
      final (success, error) =
          await _authService.registerWithEmail(email, password, displayName);
      if (!success) {
        _authError = error;
        _isAuthLoading = false;
        notifyListeners();
        return false;
      }
      return true;
    } catch (e) {
      _authError = 'Registration failed: $e';
      _isAuthLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> logout() async {
    try {
      await _authService.logout();
      _currentUser = null;
      _allTasks.clear();
      _selectedTask = null;
      _searchQuery = '';
      _priorityFilter = null;
      _statusFilter = null;
      notifyListeners();
      return true;
    } catch (e) {
      _authError = 'Logout failed: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateProfile({
    required String uid,
    String? displayName,
    String? phoneNumber,
  }) async {
    try {
      final (success, error) = await _authService.updateUserProfile(
        uid: uid,
        displayName: displayName,
        phoneNumber: phoneNumber,
      );
      if (success && _currentUser != null) {
        _currentUser = UserProfile(
          uid: _currentUser!.uid,
          email: _currentUser!.email,
          displayName: displayName ?? _currentUser!.displayName,
          photoUrl: _currentUser!.photoUrl,
          phoneNumber: phoneNumber ?? _currentUser!.phoneNumber,
          createdAt: _currentUser!.createdAt,
          authMethod: _currentUser!.authMethod,
        );
        notifyListeners();
      }
      return success;
    } catch (e) {
      _authError = 'Update failed: $e';
      notifyListeners();
      return false;
    }
  }

  // ==================== TASK METHODS ====================

  void _loadTasks(String userId) {
    _isTaskLoading = true;
    _taskError = null;
    _taskService.loadUserTasks(userId);
    notifyListeners();
  }

  Future<bool> addTask(Task task) async {
    if (_currentUser == null) {
      _taskError = 'Not authenticated';
      notifyListeners();
      return false;
    }

    _isTaskLoading = true;
    _taskError = null;
    notifyListeners();

    try {
      final newTask = await _taskService.addTask(_currentUser!.uid, task);
      if (newTask != null) {
        _globalSuccessMessage = 'Task created successfully';
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      _taskError = 'Failed to create task: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateTask(Task task) async {
    if (_currentUser == null) {
      _taskError = 'Not authenticated';
      notifyListeners();
      return false;
    }

    try {
      final success = await _taskService.updateTask(_currentUser!.uid, task);
      if (success) {
        _selectedTask = task;
        _globalSuccessMessage = 'Task updated successfully';
        notifyListeners();
      }
      return success;
    } catch (e) {
      _taskError = 'Failed to update task: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteTask(int taskId) async {
    if (_currentUser == null) {
      _taskError = 'Not authenticated';
      notifyListeners();
      return false;
    }

    try {
      final success = await _taskService.deleteTask(_currentUser!.uid, taskId);
      if (success) {
        if (_selectedTask?.id == taskId) {
          _selectedTask = null;
        }
        _globalSuccessMessage = 'Task deleted successfully';
        notifyListeners();
      }
      return success;
    } catch (e) {
      _taskError = 'Failed to delete task: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> toggleTaskCompletion(int taskId) async {
    if (_currentUser == null) {
      _taskError = 'Not authenticated';
      notifyListeners();
      return false;
    }

    try {
      return await _taskService.toggleTaskCompletion(_currentUser!.uid, taskId);
    } catch (e) {
      _taskError = 'Failed to toggle task: $e';
      notifyListeners();
      return false;
    }
  }

  void selectTask(Task task) {
    _selectedTask = task;
    notifyListeners();
  }

  void clearSelectedTask() {
    _selectedTask = null;
    notifyListeners();
  }

  // ==================== FILTER & SEARCH METHODS ====================

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setPriorityFilter(TaskPriority? priority) {
    _priorityFilter = priority;
    notifyListeners();
  }

  void setStatusFilter(int? status) {
    _statusFilter = status;
    notifyListeners();
  }

  void setSortBy(String sortBy) {
    _sortBy = sortBy;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _priorityFilter = null;
    _statusFilter = null;
    notifyListeners();
  }

  // ==================== UI STATE METHODS ====================

  void setDarkMode(bool isDark) async {
    _isDarkMode = isDark;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.prefThemeMode, isDark);
    notifyListeners();
  }

  Future<void> _loadLocalPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool(AppConstants.prefThemeMode) ?? false;
    final notifEnabled =
        prefs.getBool(AppConstants.prefNotificationsEnabled) ?? true;

    // Inform task service about notification setting if needed.
    // this value is used by NotificationService directly.
    _isGlobalLoading = false;
    notifyListeners();

    if (!notifEnabled) {
      await prefs.setBool(AppConstants.prefNotificationsEnabled, notifEnabled);
    }
  }

  void setGlobalLoading(bool isLoading) {
    _isGlobalLoading = isLoading;
    notifyListeners();
  }

  void setGlobalError(String? error) {
    _globalErrorMessage = error;
    notifyListeners();
  }

  void setGlobalSuccess(String? message) {
    _globalSuccessMessage = message;
    notifyListeners();
  }

  void clearMessages() {
    _globalErrorMessage = null;
    _globalSuccessMessage = null;
    notifyListeners();
  }

  // ==================== HELPER METHODS ====================

  List<Task> _getFilteredAndSearchedTasks() {
    var filtered = _allTasks;

    // Apply status filter
    if (_statusFilter != null) {
      filtered = filtered.where((t) => t.status == _statusFilter).toList();
    }

    // Apply priority filter
    if (_priorityFilter != null) {
      filtered = filtered.where((t) => t.priority == _priorityFilter).toList();
    }

    // Apply search query
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      filtered = filtered
          .where((t) =>
              t.title.toLowerCase().contains(query) ||
              t.description.toLowerCase().contains(query))
          .toList();
    }

    // Apply sorting
    switch (_sortBy) {
      case 'priority':
        filtered.sort((a, b) {
          final priorityOrder = {'high': 0, 'medium': 1, 'low': 2};
          return (priorityOrder[a.priority.toString().split('.').last] ?? 3)
              .compareTo(
                  priorityOrder[b.priority.toString().split('.').last] ?? 3);
        });
        break;
      case 'created':
        filtered.sort((a, b) => a.id!.compareTo(b.id!));
        break;
      case 'deadline':
      default:
        filtered.sort((a, b) => a.deadline.compareTo(b.deadline));
        break;
    }

    return filtered;
  }
}
