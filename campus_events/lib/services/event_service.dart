import '../models/event.dart';
import '../models/rsvp.dart';

/// Abstract event service interface.
/// Implemented by FirebaseEventService (production) and MockEventService (testing).
abstract class EventService {
  /// Returns all active events.
  Future<List<Event>> getAllEvents();

  /// Returns a single event by ID. Throws if not found.
  Future<Event> getEventById(String eventId);

  /// Registers a user for an event. Throws on failure.
  Future<Rsvp> registerForEvent(String userId, String userName, String eventId);

  /// Cancels a user's event registration. Throws on failure.
  Future<void> cancelRegistration(String userId, String eventId);

  /// Checks if a user has a confirmed RSVP for an event.
  bool isUserRegistered(String userId, String eventId);

  /// Returns all events the user is currently registered for.
  Future<List<Event>> getRegisteredEvents(String userId);

  /// Creates a new event in the data store. Returns the created Event.
  Future<Event> createEvent(Event event);

  /// Client-side search and filter utility.
  /// Filters events by query (matches title, description, location)
  /// and category. Static so it can be called without an instance.
  static List<Event> searchEvents(
      List<Event> events, String query, String? category) {
    return events.where((event) {
      final q = query.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          event.title.toLowerCase().contains(q) ||
          event.description.toLowerCase().contains(q) ||
          event.location.toLowerCase().contains(q);
      final matchesCategory = category == null ||
          category == 'All' ||
          event.category.toLowerCase() == category.toLowerCase();
      return matchesQuery && matchesCategory;
    }).toList();
  }
}
