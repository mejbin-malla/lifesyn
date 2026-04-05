// Analytics Service - Configure for Firebase Analytics
// Uncomment and add firebase_analytics/crashlytics to pubspec.yaml to enable

class AnalyticsService {
  static final AnalyticsService _instance = AnalyticsService._internal();

  factory AnalyticsService() => _instance;

  AnalyticsService._internal();

  /// Log custom event
  Future<void> logEvent(String eventName,
      [Map<String, Object>? parameters]) async {
    // TODO: Uncomment when Firebase Analytics is added
    // try {
    //   await _analytics.logEvent(name: eventName, parameters: parameters);
    // } catch (e) {
    //   print('Error logging event: $e');
    // }
    print('[Analytics] Event: $eventName');
  }

  /// Log screen view
  Future<void> logScreenView(String screenName) async {
    // TODO: Uncomment when Firebase Analytics is added
    // try {
    //   await _analytics.logScreenView(screenName: screenName);
    // } catch (e) {
    //   print('Error logging screen view: $e');
    // }
    print('[Analytics] Screen: $screenName');
  }

  /// Log user properties
  Future<void> setUserProperty(String name, String value) async {
    // TODO: Uncomment when Firebase Analytics is added
    // try {
    //   await _analytics.setUserProperty(name: name, value: value);
    // } catch (e) {
    //   print('Error setting user property: $e');
    // }
    print('[Analytics] Property: $name = $value');
  }

  /// Log task creation event
  Future<void> logTaskCreated() async {
    await logEvent('task_created', {
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    });
  }

  /// Log task completed event
  Future<void> logTaskCompleted() async {
    await logEvent('task_completed', {
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    });
  }

  /// Log user login
  Future<void> logUserLogin(String userId) async {
    await logEvent('user_login', {
      'user_id': userId,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    });
  }

  /// Log user signup
  Future<void> logUserSignup(String userId) async {
    await logEvent('user_signup', {
      'user_id': userId,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    });
  }

  /// Log feature usage
  Future<void> logFeatureUsage(String featureName) async {
    await logEvent('feature_usage', {
      'feature_name': featureName,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    });
  }

  /// Setup crash reporting
  static Future<void> setupCrashReporting() async {
    // TODO: Uncomment when Firebase Crashlytics is added
    // try {
    //   FlutterError.onError = (errorDetails) {
    //     FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails);
    //   };
    //   PlatformDispatcher.instance.onError = (error, stack) {
    //     FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    //     return true;
    //   };
    // } catch (e) {
    //   print('Error setting up Firebase Crashlytics: $e');
    // }
    print('[Crashlytics] Setup skipped - Firebase Crashlytics not enabled');
  }
}
