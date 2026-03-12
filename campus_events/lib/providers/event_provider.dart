import 'package:flutter/foundation.dart';
import '../models/event.dart';
import '../services/event_service.dart';

/// State management for events — loading, searching, filtering, RSVP, creation.
/// Acts as a bridge between the UI (screens) and the service layer.
/// Uses ChangeNotifier to reactively update widgets when data changes.
class EventProvider extends ChangeNotifier {
  final EventService _eventService;

  List<Event> _events = [];
  List<Event> _filteredEvents = [];
  List<Event> _registeredEvents = [];
  Event? _selectedEvent;
  String _searchQuery = '';
  String _selectedCategory = 'All';
  bool _isLoading = false;
  String? _error;

  EventProvider(this._eventService);

  List<Event> get events => _events;
  List<Event> get filteredEvents => _filteredEvents;
  List<Event> get registeredEvents => _registeredEvents;
  Event? get selectedEvent => _selectedEvent;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Load all events from the service.
  Future<void> loadEvents() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _events = await _eventService.getAllEvents();
      _applyFilters();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load a single event by ID.
  /// Instantly populates from cache if available, then refreshes from service.
  Future<void> loadEventById(String eventId) async {
    // Show cached event immediately (no loading flash)
    final cached = _events.cast<Event?>().firstWhere(
          (e) => e!.id == eventId,
          orElse: () => null,
        );
    if (cached != null) {
      _selectedEvent = cached;
      notifyListeners();
    } else {
      _isLoading = true;
      _error = null;
      notifyListeners();
    }

    try {
      _selectedEvent = await _eventService.getEventById(eventId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      // Keep cached event if refresh fails
      if (_selectedEvent == null) {
        _error = e.toString().replaceFirst('Exception: ', '');
      }
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Update the search query and re-filter.
  void updateSearch(String query) {
    _searchQuery = query;
    _applyFilters();
    notifyListeners();
  }

  /// Update the selected category and re-filter.
  void updateCategory(String category) {
    _selectedCategory = category;
    _applyFilters();
    notifyListeners();
  }

  /// Apply search and category filters.
  void _applyFilters() {
    _filteredEvents = EventService.searchEvents(
        _events, _searchQuery, _selectedCategory);
  }

  /// Load events the user is registered for (reactive).
  Future<void> loadRegisteredEvents(String userId) async {
    try {
      _registeredEvents = await _eventService.getRegisteredEvents(userId);
      notifyListeners();
    } catch (e) {
      // Silently handle — not critical
    }
  }

  /// Register user for an event.
  Future<bool> registerForEvent(
      String userId, String userName, String eventId) async {
    try {
      await _eventService.registerForEvent(userId, userName, eventId);
      await loadEventById(eventId);
      await loadRegisteredEvents(userId);
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  /// Cancel user's registration.
  Future<bool> cancelRegistration(String userId, String eventId) async {
    try {
      await _eventService.cancelRegistration(userId, eventId);
      await loadEventById(eventId);
      await loadRegisteredEvents(userId);
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  /// Check if a user is registered for an event.
  bool isUserRegistered(String userId, String eventId) {
    return _eventService.isUserRegistered(userId, eventId);
  }

  /// Get events the user is registered for.
  Future<List<Event>> getRegisteredEvents(String userId) {
    return _eventService.getRegisteredEvents(userId);
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Create a new event. Returns true on success.
  /// Delegates to EventService.createEvent and refreshes the local list.
  Future<bool> createEvent({
    required String title,
    required String description,
    required String date,
    required String time,
    required String location,
    required String category,
    required int capacity,
    required String organizerName,
  }) async {
    try {
      final event = Event(
        title: title,
        description: description,
        date: date,
        time: time,
        location: location,
        category: category,
        capacity: capacity,
        organizerName: organizerName,
      );
      await _eventService.createEvent(event);
      // Refresh event list after creation
      await loadEvents();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }
}
