/// RSVP status options for event registrations.
/// confirmed = active registration, cancelled = user withdrew, waitlisted = event full.
enum RsvpStatus { confirmed, cancelled, waitlisted }

/// Data model representing an event RSVP / registration.
/// Maps to a Firestore document in the "rsvps" collection.
/// Composite key: userId + eventId uniquely identifies a registration.
class Rsvp {
  final String id;
  final String userId;
  final String eventId;
  final String userName;
  final String eventTitle;
  final int timestamp;
  final RsvpStatus status;

  const Rsvp({
    this.id = '',
    this.userId = '',
    this.eventId = '',
    this.userName = '',
    this.eventTitle = '',
    this.timestamp = 0,
    this.status = RsvpStatus.confirmed,
  });

  Rsvp copyWith({
    String? id,
    String? userId,
    String? eventId,
    String? userName,
    String? eventTitle,
    int? timestamp,
    RsvpStatus? status,
  }) {
    return Rsvp(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      eventId: eventId ?? this.eventId,
      userName: userName ?? this.userName,
      eventTitle: eventTitle ?? this.eventTitle,
      timestamp: timestamp ?? this.timestamp,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'eventId': eventId,
      'userName': userName,
      'eventTitle': eventTitle,
      'timestamp': timestamp,
      'status': status.name,
    };
  }

  factory Rsvp.fromMap(Map<String, dynamic> map, [String? docId]) {
    return Rsvp(
      id: docId ?? map['id'] ?? '',
      userId: map['userId'] ?? '',
      eventId: map['eventId'] ?? '',
      userName: map['userName'] ?? '',
      eventTitle: map['eventTitle'] ?? '',
      timestamp: map['timestamp'] ?? 0,
      status: RsvpStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => RsvpStatus.confirmed,
      ),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Rsvp &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          userId == other.userId &&
          eventId == other.eventId &&
          status == other.status;

  @override
  int get hashCode => Object.hash(id, userId, eventId, status);

  @override
  String toString() => 'Rsvp(id: $id, userId: $userId, eventId: $eventId, status: $status)';
}
