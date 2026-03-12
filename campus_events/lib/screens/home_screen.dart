import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/routes.dart';
import '../providers/auth_provider.dart';
import '../providers/event_provider.dart';
import 'event_list_screen.dart';
import 'profile_screen.dart';

/// Home screen wrapper with bottom navigation bar.
/// Contains EventListScreen (tab 0) and ProfileScreen (tab 1).
/// Uses IndexedStack to preserve state of inactive tabs.
/// Eagerly loads events and registered events on init.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final _pages = const [
    EventListScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    // Eagerly load all events as soon as home screen is ready
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<EventProvider>().loadEvents();
      final userId = context.read<AuthProvider>().currentUser?.uid;
      if (userId != null) {
        context.read<EventProvider>().loadRegisteredEvents(userId);
      }
    });
  }

  void _onTabChanged(int index) {
    setState(() => _currentIndex = index);
    // Refresh registered events when switching to Profile tab
    if (index == 1) {
      final userId = context.read<AuthProvider>().currentUser?.uid;
      if (userId != null) {
        context.read<EventProvider>().loadRegisteredEvents(userId);
      }
    }
    // Refresh events when switching to Events tab
    if (index == 0) {
      context.read<EventProvider>().loadEvents();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _onTabChanged,
        destinations: bottomNavItems
            .map((item) => NavigationDestination(
                  icon: Icon(item.unselectedIcon),
                  selectedIcon: Icon(item.selectedIcon),
                  label: item.label,
                ))
            .toList(),
      ),
    );
  }
}
