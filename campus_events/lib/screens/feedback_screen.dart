import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/feedback_model.dart';
import '../providers/auth_provider.dart';
import '../providers/feedback_provider.dart';
import '../config/routes.dart';
import '../utils/validation_util.dart';
import '../widgets/star_rating.dart';
import '../widgets/loading_indicator.dart';

/// Feedback submission screen for past events.
class FeedbackScreen extends StatefulWidget {
  final String eventId;

  const FeedbackScreen({super.key, required this.eventId});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final _formKey = GlobalKey<FormState>();
  final _commentCtrl = TextEditingController();
  int _rating = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FeedbackProvider>().loadFeedback(widget.eventId);
    });
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  /// Validates the form and submits feedback to Firestore.
  /// Shows SnackBar on success or if there is an error (e.g. duplicate).
  Future<void> _handleSubmit() async {
    // Validate star rating separately (not part of TextFormField)
    final ratingError = ValidationUtil.validateRating(_rating);
    if (ratingError != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(
            content: Text(ratingError),
            backgroundColor: Colors.red,
          ));
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    final feedbackProvider = context.read<FeedbackProvider>();

    // Check for duplicate submission before sending the request
    final userId = auth.currentUser?.uid ?? '';
    if (feedbackProvider.hasUserSubmitted(userId, widget.eventId)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('You have already submitted feedback for this event'),
            backgroundColor: Colors.orange,
          ),
        );
      }
      return;
    }

    final feedback = FeedbackModel(
      eventId: widget.eventId,
      userId: userId,
      userName: auth.currentUser?.name ?? '',
      rating: _rating,
      comment: _commentCtrl.text.trim(),
    );

    final success = await feedbackProvider.submitFeedback(feedback);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Feedback submitted! Thank you!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.of(context).pushNamedAndRemoveUntil(
          AppRoutes.home, (route) => false);
    } else {
      // Show error from the provider (e.g. network error, duplicate)
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(feedbackProvider.error ?? 'Failed to submit feedback'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Event Feedback'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Consumer<FeedbackProvider>(
        builder: (context, feedbackProvider, _) {
          if (feedbackProvider.isLoading) {
            return const LoadingIndicator(message: 'Loading...');
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Rate This Event',
                      style: theme.textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text('Share your experience to help improve future events.',
                      style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 24),

                  // Star rating
                  Text('Your Rating',
                      style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Center(
                    child: StarRating(
                      rating: _rating,
                      onRatingChanged: (r) => setState(() => _rating = r),
                      size: 44,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Comment field
                  TextFormField(
                    controller: _commentCtrl,
                    maxLines: 5,
                    maxLength: 500,
                    decoration: const InputDecoration(
                      labelText: 'Your Feedback',
                      hintText: 'Tell us about your experience...',
                      alignLabelWithHint: true,
                    ),
                    validator: (v) =>
                        ValidationUtil.validateFeedbackComment(v ?? ''),
                  ),
                  const SizedBox(height: 8),

                  // Error message
                  if (feedbackProvider.error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(feedbackProvider.error!,
                          style: TextStyle(color: theme.colorScheme.error),
                          textAlign: TextAlign.center),
                    ),

                  // Submit button
                  ElevatedButton.icon(
                    onPressed: feedbackProvider.isLoading ? null : _handleSubmit,
                    icon: const Icon(Icons.send),
                    label: const Text('Submit Feedback'),
                  ),
                  const SizedBox(height: 32),

                  // Previous feedback
                  if (feedbackProvider.feedbackList.isNotEmpty) ...[
                    Text('Previous Feedback',
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    ...feedbackProvider.feedbackList.map((fb) => Card(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(fb.userName,
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                                fontWeight: FontWeight.bold)),
                                    StarRating(
                                        rating: fb.rating, size: 16),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(fb.comment),
                              ],
                            ),
                          ),
                        )),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
