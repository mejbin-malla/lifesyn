import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'auth_service.dart';
import 'task_service.dart';
import 'splash_screen.dart';
import 'providers/app_state.dart';
import 'navigation/navigation_service.dart';
import 'navigation/route_generator.dart';

import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kIsWeb || Platform.isAndroid || Platform.isIOS) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    debugPrint('Firebase initialized.');
  } else {
    debugPrint(
        'Firebase initialization skipped on desktop unsupported platform.');
  }

  await NotificationService().init(_navigatorKey);

  runApp(const MyApp());
}

// Create navigatorKey at app level
final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

class MyApp extends StatelessWidget {
  const MyApp();

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Initialize services
        Provider<AuthService>(create: (_) => AuthService()),
        Provider<TaskService>(create: (_) => TaskService()),
        Provider<NavigationService>(
          create: (_) {
            final navService = NavigationService();
            navService.navigatorKey = _navigatorKey;
            return navService;
          },
        ),

        // Global app state
        ChangeNotifierProvider(
          create: (context) {
            final appState = AppState();
            appState.initialize(
              context.read<AuthService>(),
              context.read<TaskService>(),
            );
            return appState;
          },
        ),
      ],
      child: Consumer<AppState>(
        builder: (context, appState, child) => MaterialApp(
          debugShowCheckedModeBanner: false,
          title: "LifeSync",
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF1976D2),
              brightness: Brightness.light,
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF1976D2),
              foregroundColor: Colors.white,
              elevation: 0,
            ),
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF1976D2),
              brightness: Brightness.dark,
            ),
          ),
          themeMode: appState.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          home: const SplashScreen(),
          onGenerateRoute: AppRouteGenerator.generateRoute,
          navigatorKey: _navigatorKey,
        ),
      ),
    );
  }
}
