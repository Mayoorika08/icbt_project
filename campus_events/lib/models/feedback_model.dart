/// Data model for event feedback / reviews.
/// Maps to a Firestore document in the "feedback" collection.
/// Named FeedbackModel to avoid conflict with Flutter's Feedback widget.
class FeedbackModel {
  final String id;
  final String eventId;
  final String userId;
  final String userName;
  final int rating;
  final String comment;
  final int timestamp;

  const FeedbackModel({
    this.id = '',
    this.eventId = '',
    this.userId = '',
    this.userName = '',
    this.rating = 0,
    this.comment = '',
    this.timestamp = 0,
  });

  FeedbackModel copyWith({
    String? id,
    String? eventId,
    String? userId,
    String? userName,
    int? rating,
    String? comment,
    int? timestamp,
  }) {
    return FeedbackModel(
      id: id ?? this.id,
      eventId: eventId ?? this.eventId,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      rating: rating ?? this.rating,
      comment: comment ?? this.comment,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'eventId': eventId,
      'userId': userId,
      'userName': userName,
      'rating': rating,
      'comment': comment,
      'timestamp': timestamp,
    };
  }

  factory FeedbackModel.fromMap(Map<String, dynamic> map, [String? docId]) {
    return FeedbackModel(
      id: docId ?? map['id'] ?? '',
      eventId: map['eventId'] ?? '',
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      rating: map['rating'] ?? 0,
      comment: map['comment'] ?? '',
      timestamp: map['timestamp'] ?? 0,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FeedbackModel &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          eventId == other.eventId &&
          userId == other.userId &&
          rating == other.rating &&
          comment == other.comment;

  @override
  int get hashCode => Object.hash(id, eventId, userId, rating, comment);

  @override
  String toString() =>
      'FeedbackModel(id: $id, eventId: $eventId, userId: $userId, rating: $rating)';
}
