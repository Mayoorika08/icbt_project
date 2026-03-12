import '../../models/event.dart';
import '../../models/rsvp.dart';
import '../event_service.dart';

/// Mock implementation of EventService for testing and development.
/// Uses in-memory data — same 10 campus events as the Kotlin version.
class MockEventService implements EventService {
  final List<Event> _mockEvents = [
    // Past Events (available for feedback)
    Event(
      id: 'evt1',
      title: 'AI & Machine Learning Workshop',
      description:
          'An intensive hands-on workshop covering the fundamentals of artificial intelligence and machine learning.',
      date: '2026-02-15',
      time: '10:00',
      location: 'Computer Lab 301, Engineering Building',
      category: 'Workshop',
      capacity: 50,
      registeredCount: 48,
      organizerName: 'Computer Science Department',
    ),
    Event(
      id: 'evt2',
      title: 'Cultural Night: Around the World',
      description:
          'Experience the diversity of our campus! Students from over 30 countries showcase their culture.',
      date: '2026-02-20',
      time: '18:00',
      location: 'Main Auditorium & Courtyard',
      category: 'Cultural',
      capacity: 300,
      registeredCount: 280,
      organizerName: 'International Student Council',
    ),
    // Upcoming Events
    Event(
      id: 'evt3',
      title: 'Annual Tech Symposium 2026',
      description:
          'Join us for a day of cutting-edge technology talks, workshops, and networking with speakers from Google, Microsoft, and Amazon.',
      date: '2026-03-15',
      time: '09:00',
      location: 'Grand Auditorium, Building A',
      category: 'Academic',
      capacity: 200,
      registeredCount: 145,
      organizerName: 'CS Department & Tech Club',
    ),
    Event(
      id: 'evt4',
      title: 'Inter-College Basketball Tournament',
      description:
          'The annual inter-college basketball championship. Come support your team!',
      date: '2026-03-20',
      time: '10:00',
      location: 'University Sports Complex',
      category: 'Sports',
      capacity: 500,
      registeredCount: 380,
      organizerName: 'Sports Committee',
    ),
    Event(
      id: 'evt5',
      title: 'Career Fair 2026',
      description:
          'Meet recruiters from over 50 top companies across tech, finance, healthcare, and more.',
      date: '2026-03-25',
      time: '09:00',
      location: 'University Exhibition Hall',
      category: 'Career',
      capacity: 1000,
      registeredCount: 650,
      organizerName: 'Career Services Center',
    ),
    Event(
      id: 'evt6',
      title: 'Photography Masterclass',
      description:
          'Learn professional photography techniques from award-winning photographer Sarah Chen.',
      date: '2026-04-01',
      time: '14:00',
      location: 'Art Building, Room 205',
      category: 'Workshop',
      capacity: 30,
      registeredCount: 28,
      organizerName: 'Photography & Art Club',
    ),
    Event(
      id: 'evt7',
      title: 'Spring Music Festival',
      description:
          'A vibrant outdoor music festival featuring student bands, solo artists, and a surprise guest.',
      date: '2026-04-10',
      time: '16:00',
      location: 'Open Air Theatre & Campus Green',
      category: 'Cultural',
      capacity: 800,
      registeredCount: 500,
      organizerName: 'Music Society & Student Union',
    ),
    Event(
      id: 'evt8',
      title: '48-Hour Hackathon',
      description:
          'Build innovative solutions for real-world problems in this intense 48-hour coding marathon.',
      date: '2026-04-15',
      time: '08:00',
      location: 'Innovation Center, Floor 2',
      category: 'Academic',
      capacity: 150,
      registeredCount: 120,
      organizerName: 'Tech Club & Innovation Lab',
    ),
    Event(
      id: 'evt9',
      title: 'Yoga & Wellness Day',
      description:
          'Take a break from studies and join us for a morning of yoga, meditation, and wellness activities.',
      date: '2026-04-20',
      time: '07:00',
      location: 'Campus Lawn (near Library)',
      category: 'Social',
      capacity: 100,
      registeredCount: 45,
      organizerName: 'Student Wellness Committee',
    ),
    Event(
      id: 'evt10',
      title: 'Undergraduate Research Symposium',
      description:
          'Showcase your research or attend presentations from fellow undergraduates across all disciplines.',
      date: '2026-05-01',
      time: '10:00',
      location: 'Conference Hall B, Library Complex',
      category: 'Academic',
      capacity: 250,
      registeredCount: 100,
      organizerName: 'Office of Research & Innovation',
    ),
  ];

  final List<Rsvp> _mockRsvps = [
    Rsvp(
      id: 'rsvp1',
      userId: 'user1',
      eventId: 'evt1',
      userName: 'John Doe',
      eventTitle: 'AI & Machine Learning Workshop',
      timestamp: 1707900000000,
      status: RsvpStatus.confirmed,
    ),
    Rsvp(
      id: 'rsvp2',
      userId: 'user1',
      eventId: 'evt3',
      userName: 'John Doe',
      eventTitle: 'Annual Tech Symposium 2026',
      timestamp: 1708500000000,
      status: RsvpStatus.confirmed,
    ),
    Rsvp(
      id: 'rsvp3',
      userId: 'user2',
      eventId: 'evt2',
      userName: 'Jane Smith',
      eventTitle: 'Cultural Night: Around the World',
      timestamp: 1708200000000,
      status: RsvpStatus.confirmed,
    ),
  ];

  @override
  Future<List<Event>> getAllEvents() async {
    return _mockEvents.where((e) => e.isActive).toList();
  }

  @override
  Future<Event> getEventById(String eventId) async {
    final event = _mockEvents.cast<Event?>().firstWhere(
          (e) => e!.id == eventId,
          orElse: () => null,
        );
    if (event == null) throw Exception('Event not found');
    return event;
  }

  @override
  Future<Rsvp> registerForEvent(
      String userId, String userName, String eventId) async {
    final existing = _mockRsvps.any(
      (r) =>
          r.userId == userId &&
          r.eventId == eventId &&
          r.status == RsvpStatus.confirmed,
    );
    if (existing) throw Exception('You are already registered for this event');

    final eventIndex = _mockEvents.indexWhere((e) => e.id == eventId);
    if (eventIndex < 0) throw Exception('Event not found');

    final event = _mockEvents[eventIndex];
    if (event.isFull) {
      throw Exception('This event is full. No spots available.');
    }

    final rsvp = Rsvp(
      id: 'rsvp${_mockRsvps.length + 1}',
      userId: userId,
      eventId: eventId,
      userName: userName,
      eventTitle: event.title,
      timestamp: DateTime.now().millisecondsSinceEpoch,
      status: RsvpStatus.confirmed,
    );
    _mockRsvps.add(rsvp);

    _mockEvents[eventIndex] = event.copyWith(
      registeredCount: event.registeredCount + 1,
    );

    return rsvp;
  }

  @override
  Future<void> cancelRegistration(String userId, String eventId) async {
    final rsvpIndex = _mockRsvps.indexWhere(
      (r) =>
          r.userId == userId &&
          r.eventId == eventId &&
          r.status == RsvpStatus.confirmed,
    );
    if (rsvpIndex < 0) throw Exception('No registration found for this event');

    _mockRsvps[rsvpIndex] =
        _mockRsvps[rsvpIndex].copyWith(status: RsvpStatus.cancelled);

    final eventIndex = _mockEvents.indexWhere((e) => e.id == eventId);
    if (eventIndex >= 0) {
      final event = _mockEvents[eventIndex];
      _mockEvents[eventIndex] = event.copyWith(
        registeredCount: (event.registeredCount - 1).clamp(0, event.capacity),
      );
    }
  }

  @override
  bool isUserRegistered(String userId, String eventId) {
    return _mockRsvps.any(
      (r) =>
          r.userId == userId &&
          r.eventId == eventId &&
          r.status == RsvpStatus.confirmed,
    );
  }

  /// Creates a new event in the mock data store.
  @override
  Future<Event> createEvent(Event event) async {
    final newEvent = event.copyWith(id: 'evt${_mockEvents.length + 1}');
    _mockEvents.add(newEvent);
    return newEvent;
  }

  @override
  Future<List<Event>> getRegisteredEvents(String userId) async {
    final registeredEventIds = _mockRsvps
        .where((r) => r.userId == userId && r.status == RsvpStatus.confirmed)
        .map((r) => r.eventId)
        .toSet();
    return _mockEvents.where((e) => registeredEventIds.contains(e.id)).toList();
  }
}
