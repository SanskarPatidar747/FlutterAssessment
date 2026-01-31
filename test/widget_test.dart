import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/main.dart';

void main() {
  testWidgets('Task Manager app loads correctly', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const TaskManagerApp());

    // Wait for splash screen and navigation
    await tester.pumpAndSettle(const Duration(seconds: 3));

    // Verify that the app loads (either splash screen or task list screen)
    expect(
      find.text('Task Manager'),
      findsWidgets,
      reason: 'App title should be present',
    );
  });
}
