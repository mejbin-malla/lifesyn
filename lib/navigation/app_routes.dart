/// Navigation route definitions for the entire app
class AppRoutes {
  // Splash/Onboarding Routes
  static const String splash = '/splash';

  // Authentication Routes
  static const String login = '/login';
  static const String register = '/register';

  // Main Navigation Routes
  static const String dashboard = '/dashboard';
  static const String home = '/home';
  static const String tasks = '/tasks';
  static const String smartPlanner = '/smart-planner';
  static const String profile = '/profile';

  // Lab 9: API demo screen
  static const String apiDemo = '/api-demo';

  // Modal Routes (don't replace current screen)
  static const String settings = '/settings';
  static const String createTask = '/create-task';
  static const String editTask = '/edit-task';

  // Details Routes
  static const String taskDetails = '/task-details';
  static const String examDetails = '/exam-details';

  // Onboarding
  static const String onboarding = '/onboarding';

  // Error Routes
  static const String notFound = '/not-found';
  static const String error = '/error';
}

/// Arguments passed between screens
class NavigationArguments {
  final Map<String, dynamic> data;

  NavigationArguments({required this.data});

  T? getArgument<T>(String key) => data[key] as T?;

  bool hasArgument(String key) => data.containsKey(key);
}

/// Named constructor shortcuts for common argument types
extension NavigationArgumentsExtension on NavigationArguments {
  static NavigationArguments withTaskId(int taskId) {
    return NavigationArguments(data: {'taskId': taskId});
  }

  static NavigationArguments withExamId(int examId) {
    return NavigationArguments(data: {'examId': examId});
  }

  static NavigationArguments withMessage(String message) {
    return NavigationArguments(data: {'message': message});
  }

  static NavigationArguments withError(String error) {
    return NavigationArguments(data: {'error': error});
  }
}

/// Result returned from modal/dialog screens
class NavigationResult<T> {
  final bool success;
  final T? data;
  final String? error;

  NavigationResult({
    required this.success,
    this.data,
    this.error,
  });

  factory NavigationResult.success(T? data) {
    return NavigationResult(success: true, data: data);
  }

  factory NavigationResult.failure(String error) {
    return NavigationResult(success: false, error: error);
  }

  factory NavigationResult.cancelled() {
    return NavigationResult(success: false, error: 'Cancelled');
  }
}
