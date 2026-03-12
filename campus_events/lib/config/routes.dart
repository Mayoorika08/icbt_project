import 'package:flutter/material.dart';

/// All named route constants for navigation.
class AppRoutes {
  AppRoutes._();

  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String eventDetail = '/event-detail';
  static const String feedback = '/feedback';
  static const String eventList = '/events';
  static const String profile = '/profile';
  static const String createEvent = '/create-event';
}

/// Data class defining a bottom navigation tab item.
class BottomNavItem {
  final String label;
  final String route;
  final IconData selectedIcon;
  final IconData unselectedIcon;

  const BottomNavItem({
    required this.label,
    required this.route,
    required this.selectedIcon,
    required this.unselectedIcon,
  });
}

/// Bottom navigation tab definitions.
const List<BottomNavItem> bottomNavItems = [
  BottomNavItem(
    label: 'Events',
    route: '/events',
    selectedIcon: Icons.event,
    unselectedIcon: Icons.event_outlined,
  ),
  BottomNavItem(
    label: 'Profile',
    route: '/profile',
    selectedIcon: Icons.person,
    unselectedIcon: Icons.person_outline,
  ),
];
