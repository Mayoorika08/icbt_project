import '../models/feedback_model.dart';

/// Abstract feedback service interface.
/// Implemented by FirebaseFeedbackService (production) and MockFeedbackService (testing).
abstract class FeedbackService {
  /// Submits feedback for an event. Throws on duplicate.
  Future<FeedbackModel> submitFeedback(FeedbackModel feedback);

  /// Returns all feedback entries for a given event.
  Future<List<FeedbackModel>> getFeedbackForEvent(String eventId);

  /// Checks if a user has already submitted feedback for an event.
  bool hasUserSubmittedFeedback(String userId, String eventId);
}
