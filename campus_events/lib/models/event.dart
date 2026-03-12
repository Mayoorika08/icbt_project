/// Data model representing a campus event.
/// Maps to a Firestore document in the "events" collection.
/// Contains all event details: title, date, time, location, capacity, etc.
/// The [fromMap] factory constructor deserializes Firestore snapshot data.
class Event {
  final String id;
  final String title;
  final String description;
  final String date;
  final String time;
  final String location;
  final String category;
  final int capacity;
  final int registeredCount;
  final String organizerName;
  final bool isActive;

  const Event({
    this.id = '',
    this.title = '',
    this.description = '',
    this.date = '',
    this.time = '',
    this.location = '',
    this.category = 'Academic',
    this.capacity = 0,
    this.registeredCount = 0,
    this.organizerName = '',
    this.isActive = true,
  });

  /// Number of spots still open for registration.
  int get availableSpots => (capacity - registeredCount).clamp(0, capacity);

  /// Whether the event has reached full capacity.
  bool get isFull => registeredCount >= capacity;

  Event copyWith({
    String? id,
    String? title,
    String? description,
    String? date,
    String? time,
    String? location,
    String? category,
    int? capacity,
    int? registeredCount,
    String? organizerName,
    bool? isActive,
  }) {
    return Event(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      date: date ?? this.date,
      time: time ?? this.time,
      location: location ?? this.location,
      category: category ?? this.category,
      capacity: capacity ?? this.capacity,
      registeredCount: registeredCount ?? this.registeredCount,
      organizerName: organizerName ?? this.organizerName,
      isActive: isActive ?? this.isActive,
    );
  }

  /// Converts to a Firestore-compatible map.
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'date': date,
      'time': time,
      'location': location,
      'category': category,
      'capacity': capacity,
      'registeredCount': registeredCount,
      'organizerName': organizerName,
      'isActive': isActive,
    };
  }

  /// Creates an Event from a Firestore document snapshot.
  factory Event.fromMap(Map<String, dynamic> map, [String? docId]) {
    return Event(
      id: docId ?? map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      date: map['date'] ?? '',
      time: map['time'] ?? '',
      location: map['location'] ?? '',
      category: map['category'] ?? 'Academic',
      capacity: map['capacity'] ?? 0,
      registeredCount: map['registeredCount'] ?? 0,
      organizerName: map['organizerName'] ?? '',
      isActive: map['isActive'] ?? true,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Event &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          description == other.description &&
          date == other.date &&
          time == other.time &&
          location == other.location &&
          category == other.category &&
          capacity == other.capacity &&
          registeredCount == other.registeredCount &&
          organizerName == other.organizerName &&
          isActive == other.isActive;

  @override
  int get hashCode => Object.hash(
      id, title, description, date, time, location, category, capacity,
      registeredCount, organizerName, isActive);

  @override
  String toString() => 'Event(id: $id, title: $title, date: $date)';
}
