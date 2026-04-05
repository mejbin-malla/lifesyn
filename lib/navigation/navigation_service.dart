import 'package:flutter/material.dart';
import 'app_routes.dart';

/// Service for managing all navigation operations throughout the app
class NavigationService {
  static final NavigationService _instance = NavigationService._internal();

  factory NavigationService() => _instance;

  NavigationService._internal();

  late GlobalKey<NavigatorState> navigatorKey;

  /// Initialize the navigation service with navigator key from MaterialApp
  void initialize(GlobalKey<NavigatorState> key) {
    navigatorKey = key;
  }

  /// Push named route with optional arguments
  Future<T?> pushNamed<T>(
    String routeName, {
    NavigationArguments? arguments,
    bool replace = false,
  }) async {
    try {
      if (replace) {
        return navigatorKey.currentState?.pushReplacementNamed(
          routeName,
          arguments: arguments,
        ) as Future<T?>?;
      } else {
        return navigatorKey.currentState?.pushNamed<T>(
          routeName,
          arguments: arguments,
        );
      }
    } catch (e) {
      print('Navigation error: $e');
      return null;
    }
  }

  /// Push named route and clear all previous routes
  Future<T?> pushNamedAndRemoveUntil<T>(
    String routeName, {
    NavigationArguments? arguments,
    bool Function(Route)? predicate,
  }) async {
    try {
      return navigatorKey.currentState?.pushNamedAndRemoveUntil<T>(
        routeName,
        predicate ?? (route) => false,
        arguments: arguments,
      );
    } catch (e) {
      print('Navigation error: $e');
      return null;
    }
  }

  /// Show bottom sheet (for tasks, filters, etc.)
  Future<T?> showBottomSheet<T>({
    required Widget Function(BuildContext) builder,
    bool enableDrag = true,
    bool isDismissible = true,
    Color? backgroundColor,
  }) async {
    try {
      return showModalBottomSheet<T>(
        context: navigatorKey.currentContext!,
        builder: builder,
        enableDrag: enableDrag,
        isDismissible: isDismissible,
        backgroundColor: backgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      );
    } catch (e) {
      print('Bottom sheet error: $e');
      return null;
    }
  }

  /// Show a material dialog
  Future<T?> displayDialog<T>({
    required Widget Function(BuildContext) builder,
    bool barrierDismissible = true,
  }) async {
    try {
      if (navigatorKey.currentContext == null) {
        throw Exception('No context available for dialog');
      }
      return showDialog<T>(
        context: navigatorKey.currentContext!,
        builder: builder,
        barrierDismissible: barrierDismissible,
      );
    } catch (e) {
      print('Dialog error: $e');
      return null;
    }
  }

  /// Show snackbar
  void showSnackBar({
    required String message,
    SnackBarAction? action,
    Duration duration = const Duration(seconds: 2),
    Color backgroundColor = const Color(0xFF1976D2),
  }) {
    try {
      ScaffoldMessenger.of(navigatorKey.currentContext!).showSnackBar(
        SnackBar(
          content: Text(message),
          action: action,
          duration: duration,
          backgroundColor: backgroundColor,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      print('SnackBar error: $e');
    }
  }

  /// Pop current screen
  void pop<T>({T? result}) {
    try {
      navigatorKey.currentState?.pop(result);
    } catch (e) {
      print('Pop error: $e');
    }
  }

  /// Pop multiple screens until predicate is met
  void popUntil(bool Function(Route) predicate) {
    try {
      navigatorKey.currentState?.popUntil(predicate);
    } catch (e) {
      print('PopUntil error: $e');
    }
  }

  /// Pop all and navigate to home
  Future<void> popAllAndNavigateToHome() async {
    await pushNamedAndRemoveUntil(
      AppRoutes.dashboard,
      predicate: (route) => false,
    );
  }

  /// Pop all and navigate to login
  Future<void> popAllAndNavigateToLogin() async {
    await pushNamedAndRemoveUntil(
      AppRoutes.login,
      predicate: (route) => false,
    );
  }

  /// Check if can pop
  bool canPop() {
    return navigatorKey.currentState?.canPop() ?? false;
  }

  /// Get current route name
  String? getCurrentRouteName() {
    String? routeName;
    navigatorKey.currentState?.popUntil((route) {
      routeName = route.settings.name;
      return true;
    });
    return routeName;
  }
}
