import 'package:flutter/material.dart';
import '../splash_screen.dart';
import '../login_screen.dart';
import '../register_screen.dart';
import '../dashboard_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/api_demo_screen.dart';
import '../dialogs/task_creation_dialog.dart';
import '../task_model.dart';
import 'app_routes.dart';

/// Route generator for all named routes in the app
class AppRouteGenerator {
  /// Generate routes with proper arguments handling
  static Route<dynamic> generateRoute(RouteSettings settings) {
    final args = settings.arguments;

    switch (settings.name) {
      case AppRoutes.splash:
        return _buildRoute(
          settings: settings,
          page: const SplashScreen(),
          transition: PageTransitionType.fade,
        );

      case AppRoutes.login:
        return _buildRoute(
          settings: settings,
          page: const LoginScreen(),
          transition: PageTransitionType.fade,
        );

      case AppRoutes.register:
        return _buildRoute(
          settings: settings,
          page: const RegisterScreen(),
          transition: PageTransitionType.slideRight,
        );

      case AppRoutes.dashboard:
        return _buildRoute(
          settings: settings,
          page: DashboardScreen(initialTab: 0),
          transition: PageTransitionType.fade,
        );

      case AppRoutes.home:
        return _buildRoute(
          settings: settings,
          page: DashboardScreen(initialTab: 0),
          transition: PageTransitionType.fade,
        );

      case AppRoutes.tasks:
        return _buildRoute(
          settings: settings,
          page: DashboardScreen(initialTab: 1),
          transition: PageTransitionType.fade,
        );

      case AppRoutes.smartPlanner:
        return _buildRoute(
          settings: settings,
          page: DashboardScreen(initialTab: 2),
          transition: PageTransitionType.fade,
        );

      case AppRoutes.settings:
        return _buildRoute(
          settings: settings,
          page: SettingsScreen(),
          transition: PageTransitionType.slideUp,
        );

      case AppRoutes.profile:
        return _buildRoute(
          settings: settings,
          page: ProfileScreen(),
          transition: PageTransitionType.slideRight,
        );

      case AppRoutes.apiDemo:
        return _buildRoute(
          settings: settings,
          page: ApiDemoScreen(),
          transition: PageTransitionType.slideRight,
        );

      case AppRoutes.createTask:
        return _buildRoute(
          settings: settings,
          page: TaskCreationDialog(
            onTaskCreated: (task) {},
          ),
          transition: PageTransitionType.slideUp,
        );

      case AppRoutes.editTask:
        if (args is NavigationArguments) {
          final task = args.getArgument<Task>('task');
          if (task != null) {
            return _buildRoute(
              settings: settings,
              page: TaskCreationDialog(
                existingTask: task,
                onTaskCreated: (_) {},
              ),
              transition: PageTransitionType.slideUp,
            );
          }
        }
        return _errorRoute(settings);

      case AppRoutes.notFound:
        return _buildRoute(
          settings: settings,
          page: const NotFoundScreen(),
          transition: PageTransitionType.fade,
        );

      default:
        return _errorRoute(settings);
    }
  }

  /// Build a route with specified transition
  static PageRoute<dynamic> _buildRoute({
    required RouteSettings settings,
    required Widget page,
    required PageTransitionType transition,
  }) {
    switch (transition) {
      case PageTransitionType.slideRight:
        return _SlideRightPageRoute(
          settings: settings,
          child: page,
        );

      case PageTransitionType.slideUp:
        return _SlideUpPageRoute(
          settings: settings,
          child: page,
        );

      case PageTransitionType.fade:
        return _FadePageRoute(
          settings: settings,
          child: page,
        );
    }
  }

  /// Handle unknown routes
  static PageRoute<dynamic> _errorRoute(RouteSettings settings) {
    return _FadePageRoute(
      settings: settings,
      child: const NotFoundScreen(),
    );
  }
}

/// Page transition types
enum PageTransitionType { fade, slideRight, slideUp }

/// Fade transition
class _FadePageRoute extends PageRouteBuilder {
  final Widget child;

  _FadePageRoute({
    required this.child,
    required RouteSettings settings,
  }) : super(
          settings: settings,
          pageBuilder: (context, animation, secondaryAnimation) => child,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: animation,
              child: child,
            );
          },
          transitionDuration: const Duration(milliseconds: 300),
        );
}

/// Slide right transition
class _SlideRightPageRoute extends PageRouteBuilder {
  final Widget child;

  _SlideRightPageRoute({
    required this.child,
    required RouteSettings settings,
  }) : super(
          settings: settings,
          pageBuilder: (context, animation, secondaryAnimation) => child,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            const begin = Offset(-1.0, 0.0);
            const end = Offset.zero;
            const curve = Curves.easeInOutCubic;

            var tween =
                Tween(begin: begin, end: end).chain(CurveTween(curve: curve));

            return SlideTransition(
              position: animation.drive(tween),
              child: child,
            );
          },
          transitionDuration: const Duration(milliseconds: 400),
        );
}

/// Slide up transition
class _SlideUpPageRoute extends PageRouteBuilder {
  final Widget child;

  _SlideUpPageRoute({
    required this.child,
    required RouteSettings settings,
  }) : super(
          settings: settings,
          pageBuilder: (context, animation, secondaryAnimation) => child,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            const begin = Offset(0.0, 1.0);
            const end = Offset.zero;
            const curve = Curves.easeInOutCubic;

            var tween =
                Tween(begin: begin, end: end).chain(CurveTween(curve: curve));

            return SlideTransition(
              position: animation.drive(tween),
              child: child,
            );
          },
          transitionDuration: const Duration(milliseconds: 400),
        );
}

/// Screen shown when route is not found
class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Page Not Found'),
        backgroundColor: const Color(0xFF1976D2),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              '404 - Page Not Found',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            const Text('The page you are looking for does not exist.'),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1976D2),
              ),
              child: const Text('Go Back'),
            ),
          ],
        ),
      ),
    );
  }
}
