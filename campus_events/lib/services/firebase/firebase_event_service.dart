import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/event.dart';
import '../../models/rsvp.dart';
import '../auth_service.dart';
import '../event_service.dart';

/// Production Firestore implementation for event and RSVP operations.
/// Events are stored in the "events" collection.
/// RSVPs are stored in the "rsvps" collection with composite userId+eventId keys.
class FirebaseEventService implements EventService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // AuthService reference available for future user-context operations
  final AuthService authService;

  /// Local cache of RSVPs to enable synchronous [isUserRegistered] checks.
  final List<Rsvp> _rsvpCache = [];

  FirebaseEventService(this.authService);

  /// Fetches all active events from Firestore, ordered by date ascending.
  /// Uses a where clause to filter only active events and orderBy for sorting.
  @override
  Future<List<Event>> getAllEvents() async {
    try {
      final snapshot = await _firestore
          .collection('events')
          .where('isActive', isEqualTo: true)
          .orderBy('date')
          .get();

      return snapshot.docs
          .map((doc) => Event.fromMap(doc.data(), doc.id))
          .toList();
    } catch (e) {
      throw Exception('Failed to load events: ${e.toString()}');
    }
  }

  /// Fetches a single event document by its Firestore document ID.
  @override
  Future<Event> getEventById(String eventId) async {
    try {
      final doc = await _firestore.collection('events').doc(eventId).get();
      if (!doc.exists) throw Exception('Event not found');
      return Event.fromMap(doc.data()!, doc.id);
    } catch (e) {
      throw Exception('Failed to load event: ${e.toString()}');
    }
  }

  /// Registers a user for an event.
  /// 1. Checks for duplicate RSVP in Firestore (prevents double registration).
  /// 2. Checks event capacity before allowing registration.
  /// 3. Creates RSVP document and increments registeredCount atomically.
  @override
  Future<Rsvp> registerForEvent(
      String userId, String userName, String eventId) async {
    try {
      // Step 1: Check for duplicate RSVP using a Firestore query
      final existingRsvp = await _firestore
          .collection('rsvps')
          .where('userId', isEqualTo: userId)
          .where('eventId', isEqualTo: eventId)
          .where('status', isEqualTo: 'confirmed')
          .limit(1)
          .get();

      if (existingRsvp.docs.isNotEmpty) {
        throw Exception('You are already registered for this event');
      }

      // Step 2: Verify capacity
      final eventDoc = await _firestore.collection('events').doc(eventId).get();
      if (!eventDoc.exists) throw Exception('Event not found');
      final event = Event.fromMap(eventDoc.data()!, eventDoc.id);
      if (event.isFull) {
        throw Exception('This event is full. No spots available.');
      }

      // Step 3: Create RSVP and update event count in a batch
      final batch = _firestore.batch();
      final rsvpRef = _firestore.collection('rsvps').doc();
      final rsvp = Rsvp(
        id: rsvpRef.id,
        userId: userId,
        eventId: eventId,
        userName: userName,
        eventTitle: event.title,
        timestamp: DateTime.now().millisecondsSinceEpoch,
        status: RsvpStatus.confirmed,
      );
      batch.set(rsvpRef, rsvp.toMap());

      // Atomically increment the registered count on the event document
      batch.update(_firestore.collection('events').doc(eventId), {
        'registeredCount': FieldValue.increment(1),
      });

      await batch.commit();

      // Update local RSVP cache
      _rsvpCache.add(rsvp);
      return rsvp;
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Failed to register: ${e.toString()}');
    }
  }

  /// Cancels a user's confirmed RSVP.
  /// Updates the RSVP status to cancelled and decrements the event count.
  @override
  Future<void> cancelRegistration(String userId, String eventId) async {
    try {
      final snapshot = await _firestore
          .collection('rsvps')
          .where('userId', isEqualTo: userId)
          .where('eventId', isEqualTo: eventId)
          .where('status', isEqualTo: 'confirmed')
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) {
        throw Exception('No registration found for this event');
      }

      // Batch: update RSVP status + decrement event count
      final batch = _firestore.batch();
      batch.update(snapshot.docs.first.reference, {'status': 'cancelled'});
      batch.update(_firestore.collection('events').doc(eventId), {
        'registeredCount': FieldValue.increment(-1),
      });
      await batch.commit();

      // Update local cache
      _rsvpCache.removeWhere(
          (r) => r.userId == userId && r.eventId == eventId);
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Failed to cancel registration: ${e.toString()}');
    }
  }

  /// Creates a new event document in the Firestore "events" collection.
  @override
  Future<Event> createEvent(Event event) async {
    try {
      final docRef = _firestore.collection('events').doc();
      final newEvent = event.copyWith(id: docRef.id);
      await docRef.set(newEvent.toMap());
      return newEvent;
    } catch (e) {
      throw Exception('Failed to create event: ${e.toString()}');
    }
  }

  /// Synchronous check using local cache. Call [getRegisteredEvents] first
  /// to populate the cache for accurate results.
  @override
  bool isUserRegistered(String userId, String eventId) {
    return _rsvpCache.any(
      (r) =>
          r.userId == userId &&
          r.eventId == eventId &&
          r.status == RsvpStatus.confirmed,
    );
  }

  /// Fetches all events the user has a confirmed RSVP for.
  /// Also refreshes the local RSVP cache for [isUserRegistered].
  @override
  Future<List<Event>> getRegisteredEvents(String userId) async {
    try {
      // Fetch all confirmed RSVPs for this user
      final rsvpSnapshot = await _firestore
          .collection('rsvps')
          .where('userId', isEqualTo: userId)
          .where('status', isEqualTo: 'confirmed')
          .get();

      final rsvps = rsvpSnapshot.docs
          .map((doc) => Rsvp.fromMap(doc.data(), doc.id))
          .toList();

      // Refresh local cache
      _rsvpCache
        ..removeWhere((r) => r.userId == userId)
        ..addAll(rsvps);

      if (rsvps.isEmpty) return [];

      // Fetch the corresponding event documents
      final eventIds = rsvps.map((r) => r.eventId).toSet().toList();
      final List<Event> events = [];
      // Firestore whereIn supports max 10 items per query
      for (var i = 0; i < eventIds.length; i += 10) {
        final chunk = eventIds.sublist(
            i, i + 10 > eventIds.length ? eventIds.length : i + 10);
        final eventSnapshot = await _firestore
            .collection('events')
            .where(FieldPath.documentId, whereIn: chunk)
            .get();
        events.addAll(eventSnapshot.docs
            .map((doc) => Event.fromMap(doc.data(), doc.id)));
      }

      return events;
    } catch (e) {
      throw Exception('Failed to load registered events: ${e.toString()}');
    }
  }
}
