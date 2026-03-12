import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/feedback_model.dart';
import '../feedback_service.dart';

/// Production Firestore implementation for event feedback.
/// Feedback documents are stored in the "feedback" collection.
/// Duplicate prevention: queries Firestore before writing to block
/// multiple submissions by the same user for the same event.
class FirebaseFeedbackService implements FeedbackService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Local cache of submitted feedback for synchronous [hasUserSubmittedFeedback].
  final List<FeedbackModel> _feedbackCache = [];

  /// Submits feedback for an event after checking for duplicates.
  /// Uses a Firestore query to prevent the same user submitting twice.
  @override
  Future<FeedbackModel> submitFeedback(FeedbackModel feedback) async {
    try {
      // Check for duplicate submission in Firestore
      final existing = await _firestore
          .collection('feedback')
          .where('userId', isEqualTo: feedback.userId)
          .where('eventId', isEqualTo: feedback.eventId)
          .limit(1)
          .get();

      if (existing.docs.isNotEmpty) {
        throw Exception('You have already submitted feedback for this event');
      }

      // Save feedback document with server-generated ID
      final docRef = _firestore.collection('feedback').doc();
      final saved = feedback.copyWith(
        id: docRef.id,
        timestamp: DateTime.now().millisecondsSinceEpoch,
      );
      await docRef.set(saved.toMap());

      // Update local cache
      _feedbackCache.add(saved);
      return saved;
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Failed to submit feedback: ${e.toString()}');
    }
  }

  /// Fetches all feedback entries for a given event, ordered newest first.
  @override
  Future<List<FeedbackModel>> getFeedbackForEvent(String eventId) async {
    try {
      final snapshot = await _firestore
          .collection('feedback')
          .where('eventId', isEqualTo: eventId)
          .orderBy('timestamp', descending: true)
          .get();

      final list = snapshot.docs
          .map((doc) => FeedbackModel.fromMap(doc.data(), doc.id))
          .toList();

      // Refresh cache for this event
      _feedbackCache
        ..removeWhere((f) => f.eventId == eventId)
        ..addAll(list);

      return list;
    } catch (e) {
      throw Exception('Failed to load feedback: ${e.toString()}');
    }
  }

  /// Synchronous duplicate check using the local cache.
  /// For accurate results, call [getFeedbackForEvent] first.
  @override
  bool hasUserSubmittedFeedback(String userId, String eventId) {
    return _feedbackCache
        .any((f) => f.userId == userId && f.eventId == eventId);
  }
}
