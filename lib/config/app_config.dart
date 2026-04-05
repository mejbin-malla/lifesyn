import 'package:flutter/material.dart';

class AppConfig {
  // App Info
  static const String appName = 'LifeSync';
  static const String appVersion = '1.0.0';
  static const String buildNumber = '1';
  static const String appDescription =
      'Your Personal Task Manager & Smart Planner';

  // App Colors
  static const Color primaryColor = Color(0xFF1976D2);
  static const Color primaryDarkColor = Color(0xFF1565C0);
  static const Color secondaryColor = Color(0xFF0097A7);
  static const Color accentColor = Color(0xFFFF9800);

  // Feature Flags
  static const bool enableAnalytics = true;
  static const bool enableCrashReporting = true;
  static const bool enableAdMob = false;
  static const bool enablePremium = true;

  // API Endpoints (if using backend)
  static const String apiBaseUrl = 'https://api.lifesync.app';

  // Social Links
  static const String privacyPolicyUrl = 'https://lifesync.app/privacy-policy';
  static const String termsOfServiceUrl = 'https://lifesync.app/terms';
  static const String supportEmail = 'support@lifesync.app';

  // Timeouts
  static const Duration apiTimeout = Duration(seconds: 30);
  static const Duration navigationDuration = Duration(milliseconds: 300);

  // Data Limits
  static const int maxTasksPerUser = 1000;
  static const int maxTaskNameLength = 500;
  static const int maxTaskDescriptionLength = 2000;
}

class AppConstants {
  // Shared Preferences Keys
  static const String prefUserEmail = 'user_email';
  static const String prefUserName = 'user_name';
  static const String prefThemeMode = 'theme_mode';
  static const String prefLanguage = 'language';
  static const String prefNotificationsEnabled = 'notifications_enabled';
  static const String prefLastSyncTime = 'last_sync_time';

  // Error Messages
  static const String errorNetworkConnection =
      'No internet connection. Please check your network.';
  static const String errorServerError =
      'Server error. Please try again later.';
  static const String errorUnauthorized = 'Unauthorized. Please login again.';
  static const String errorNotFound = 'Resource not found.';
  static const String errorInvalidInput = 'Invalid input. Please check again.';
  static const String errorUnknown =
      'An unknown error occurred. Please try again.';

  // Success Messages
  static const String successTaskCreated = 'Task created successfully';
  static const String successTaskUpdated = 'Task updated successfully';
  static const String successTaskDeleted = 'Task deleted successfully';
  static const String successProfileUpdated = 'Profile updated successfully';
  static const String successLogoutSuccess = 'Logged out successfully';

  // Validation Messages
  static const String validationEmailInvalid = 'Please enter a valid email';
  static const String validationPasswordShort =
      'Password must be at least 6 characters';
  static const String validationPasswordMismatch = 'Passwords do not match';
  static const String validationNameRequired = 'Name is required';
  static const String validationEmailRequired = 'Email is required';
  static const String validationPasswordRequired = 'Password is required';
}
