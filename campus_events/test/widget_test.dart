// Basic Flutter widget test for Campus Events app.

import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:campus_events/main.dart';
import 'package:campus_events/providers/auth_provider.dart';
import 'package:campus_events/providers/event_provider.dart';
import 'package:campus_events/providers/feedback_provider.dart';
import 'package:campus_events/services/mock/mock_auth_service.dart';
import 'package:campus_events/services/mock/mock_event_service.dart';
import 'package:campus_events/services/mock/mock_feedback_service.dart';

void main() {
  testWidgets('App smoke test — shows login screen', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider(MockAuthService())),
          ChangeNotifierProvider(create: (_) => EventProvider(MockEventService())),
          ChangeNotifierProvider(create: (_) => FeedbackProvider(MockFeedbackService())),
        ],
        child: const CampusEventsApp(),
      ),
    );

    // Verify the login screen is shown
    expect(find.text('Campus Events'), findsOneWidget);
  });
}
