import '../../models/feedback_model.dart';
import '../feedback_service.dart';

/// Mock implementation of FeedbackService for testing and development.
/// Uses in-memory data with 2 pre-existing feedback entries.
class MockFeedbackService implements FeedbackService {
  final List<FeedbackModel> _mockFeedback = [
    FeedbackModel(
      id: 'fb1',
      eventId: 'evt1',
      userId: 'user1',
      userName: 'John Doe',
      rating: 5,
      comment: 'Fantastic workshop! Learned a lot about AI and ML.',
      timestamp: 1708500000000,
    ),
    FeedbackModel(
      id: 'fb2',
      eventId: 'evt2',
      userId: 'user2',
      userName: 'Jane Smith',
      rating: 4,
      comment: 'Amazing cultural showcase with great food and performances.',
      timestamp: 1708700000000,
    ),
  ];

  @override
  Future<FeedbackModel> submitFeedback(FeedbackModel feedback) async {
    final alreadySubmitted = _mockFeedback.any(
      (f) => f.userId == feedback.userId && f.eventId == feedback.eventId,
    );
    if (alreadySubmitted) {
      throw Exception('You have already submitted feedback for this event');
    }

    final saved = feedback.copyWith(
      id: 'fb${_mockFeedback.length + 1}',
      timestamp: DateTime.now().millisecondsSinceEpoch,
    );
    _mockFeedback.add(saved);
    return saved;
  }

  @override
  Future<List<FeedbackModel>> getFeedbackForEvent(String eventId) async {
    return _mockFeedback.where((f) => f.eventId == eventId).toList();
  }

  @override
  bool hasUserSubmittedFeedback(String userId, String eventId) {
    return _mockFeedback
        .any((f) => f.userId == userId && f.eventId == eventId);
  }
}
