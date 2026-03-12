import 'package:flutter/foundation.dart';
import '../models/feedback_model.dart';
import '../services/feedback_service.dart';

/// State management for feedback submission and retrieval.
/// Wraps FeedbackService and tracks loading, submission, and error state.
/// Provides duplicate-check before allowing feedback submission.
class FeedbackProvider extends ChangeNotifier {
  final FeedbackService _feedbackService;

  List<FeedbackModel> _feedbackList = [];
  bool _isLoading = false;
  bool _isSubmitted = false;
  String? _error;

  FeedbackProvider(this._feedbackService);

  List<FeedbackModel> get feedbackList => _feedbackList;
  bool get isLoading => _isLoading;
  bool get isSubmitted => _isSubmitted;
  String? get error => _error;

  /// Load all feedback for an event.
  Future<void> loadFeedback(String eventId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _feedbackList = await _feedbackService.getFeedbackForEvent(eventId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Submit feedback. Returns true on success.
  Future<bool> submitFeedback(FeedbackModel feedback) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _feedbackService.submitFeedback(feedback);
      _isSubmitted = true;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Check if user already submitted feedback for an event.
  bool hasUserSubmitted(String userId, String eventId) {
    return _feedbackService.hasUserSubmittedFeedback(userId, eventId);
  }

  /// Reset submission state for a new feedback form.
  void resetState() {
    _isSubmitted = false;
    _error = null;
    _feedbackList = [];
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
