import 'package:flutter_test/flutter_test.dart';
import 'package:campus_events/config/routes.dart';

/// ============================================================
/// TEST PART 6: Navigation Route Tests
/// ============================================================

void main() {
  group('AppRoutes', () {
    // 10.1 Login route
    test('login route is /login', () {
      expect(AppRoutes.login, '/login');
    });

    // 10.2 Register route
    test('register route is /register', () {
      expect(AppRoutes.register, '/register');
    });

    // 10.3 Event list route
    test('eventList route is /events', () {
      expect(AppRoutes.eventList, '/events');
    });

    // 10.4 Profile route
    test('profile route is /profile', () {
      expect(AppRoutes.profile, '/profile');
    });

    // 10.5 Home route
    test('home route is /home', () {
      expect(AppRoutes.home, '/home');
    });

    // 10.6 Event detail route
    test('eventDetail route is /event-detail', () {
      expect(AppRoutes.eventDetail, '/event-detail');
    });

    // 10.7 Feedback route
    test('feedback route is /feedback', () {
      expect(AppRoutes.feedback, '/feedback');
    });

    // 10.8 All routes are unique
    test('all routes are unique', () {
      final routes = [
        AppRoutes.login,
        AppRoutes.register,
        AppRoutes.home,
        AppRoutes.eventList,
        AppRoutes.eventDetail,
        AppRoutes.feedback,
        AppRoutes.profile,
      ];
      expect(routes.length, routes.toSet().length);
    });
  });

  group('BottomNavItems', () {
    // 10.9 Has exactly 2 tabs
    test('bottomNavItems has 2 items', () {
      expect(bottomNavItems.length, 2);
    });

    // 10.10 First tab is Events
    test('first tab is Events', () {
      expect(bottomNavItems[0].label, 'Events');
      expect(bottomNavItems[0].route, '/events');
    });

    // 10.11 Second tab is Profile
    test('second tab is Profile', () {
      expect(bottomNavItems[1].label, 'Profile');
      expect(bottomNavItems[1].route, '/profile');
    });

    // 10.12 Events tab route matches AppRoutes
    test('Events tab route matches AppRoutes.eventList', () {
      expect(bottomNavItems[0].route, AppRoutes.eventList);
    });

    // 10.13 Profile tab route matches AppRoutes
    test('Profile tab route matches AppRoutes.profile', () {
      expect(bottomNavItems[1].route, AppRoutes.profile);
    });

    // 10.14 Tabs have different icons
    test('tabs have different selected icons', () {
      expect(bottomNavItems[0].selectedIcon,
          isNot(equals(bottomNavItems[1].selectedIcon)));
    });
  });
}
