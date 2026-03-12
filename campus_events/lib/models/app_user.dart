/// Data model representing an authenticated user.
/// Maps to a Firestore document in the "users" collection.
class AppUser {
  final String uid;
  final String name;
  final String email;
  final String studentId;
  final List<String> registeredEventIds;

  const AppUser({
    this.uid = '',
    this.name = '',
    this.email = '',
    this.studentId = '',
    this.registeredEventIds = const [],
  });

  AppUser copyWith({
    String? uid,
    String? name,
    String? email,
    String? studentId,
    List<String>? registeredEventIds,
  }) {
    return AppUser(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      studentId: studentId ?? this.studentId,
      registeredEventIds: registeredEventIds ?? this.registeredEventIds,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'studentId': studentId,
      'registeredEventIds': registeredEventIds,
    };
  }

  factory AppUser.fromMap(Map<String, dynamic> map, [String? docId]) {
    return AppUser(
      uid: docId ?? map['uid'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      studentId: map['studentId'] ?? '',
      registeredEventIds: List<String>.from(map['registeredEventIds'] ?? []),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppUser &&
          runtimeType == other.runtimeType &&
          uid == other.uid &&
          name == other.name &&
          email == other.email &&
          studentId == other.studentId;

  @override
  int get hashCode => Object.hash(uid, name, email, studentId);

  @override
  String toString() => 'AppUser(uid: $uid, name: $name, email: $email)';
}
