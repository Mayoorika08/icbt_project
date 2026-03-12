import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'config/app_theme.dart';
import 'config/routes.dart';
import 'providers/auth_provider.dart';
import 'providers/event_provider.dart';
import 'providers/feedback_provider.dart';
import 'services/auth_service.dart';
import 'services/event_service.dart';
import 'services/feedback_service.dart';
import 'services/mock/mock_auth_service.dart';
import 'services/mock/mock_event_service.dart';
import 'services/mock/mock_feedback_service.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/home_screen.dart';
import 'screens/event_detail_screen.dart';
import 'screens/feedback_screen.dart';
import 'screens/create_event_screen.dart';

/// =======================================================
/// Campus Events Manager — Main Entry Point
/// =======================================================
/// Initializes Firebase, creates service instances, and wires up
/// the Provider-based state management before launching the app.
///
/// Architecture overview:
///   Firebase → Services → Providers → Screens (UI)
///
/// To switch to mock services for development/testing:
/// 1. Comment out the Firebase initialization and Firebase service lines
/// 2. Uncomment the Mock service lines
/// 3. Import mock services instead

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ── Mock services for full-flow testing (no Firebase required) ──
  // Replace with Firebase services once you have valid firebase_options.dart
  final AuthService authService = MockAuthService();
  final EventService eventService = MockEventService();
  final FeedbackService feedbackService = MockFeedbackService();

  runApp(
    /// MultiProvider injects services into the widget tree so any
    /// screen can access auth, event, or feedback state via context.
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider(authService)),
        ChangeNotifierProvider(create: (_) => EventProvider(eventService)),
        ChangeNotifierProvider(
            create: (_) => FeedbackProvider(feedbackService)),
      ],
      child: const CampusEventsApp(),
    ),
  );
}

/// Root application widget.
class CampusEventsApp extends StatelessWidget {
  const CampusEventsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Campus Events Manager',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: const _AuthWrapper(),
      onGenerateRoute: _onGenerateRoute,
    );
  }

  static Route<dynamic>? _onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case AppRoutes.register:
        return MaterialPageRoute(builder: (_) => const RegisterScreen());
      case AppRoutes.home:
        return MaterialPageRoute(builder: (_) => const HomeScreen());
      case AppRoutes.eventDetail:
        final eventId = settings.arguments as String;
        return MaterialPageRoute(
            builder: (_) => EventDetailScreen(eventId: eventId));
      case AppRoutes.feedback:
        final eventId = settings.arguments as String;
        return MaterialPageRoute(
            builder: (_) => FeedbackScreen(eventId: eventId));
      case AppRoutes.createEvent:
        return MaterialPageRoute(
            builder: (_) => const CreateEventScreen());
      default:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
    }
  }
}

/// Auth-aware wrapper that shows the appropriate screen based on login state.
/// Shown as the initial route — switches between LoginScreen and HomeScreen
/// without pushing/popping routes, so the navigator stack stays clean.
class _AuthWrapper extends StatelessWidget {
  const _AuthWrapper();

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        // Show splash screen while checking persisted auth session
        if (!auth.isInitialized) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.school,
                      size: 80,
                      color: Theme.of(context).colorScheme.primary),
                  const SizedBox(height: 24),
                  const CircularProgressIndicator(),
                ],
              ),
            ),
          );
        }
        if (auth.isLoggedIn) {
          return const HomeScreen();
        }
        return const LoginScreen();
      },
    );
  }
}
