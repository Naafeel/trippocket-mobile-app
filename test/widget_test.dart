import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:trippocket/app/app.dart';
import 'package:trippocket/app/startup_error_app.dart';

void main() {
  testWidgets('Counter increments smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const TripPocketApp());

    expect(find.text('0'), findsOneWidget);
    expect(find.text('1'), findsNothing);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();

    expect(find.text('0'), findsNothing);
    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('StartupErrorApp displays user-facing startup error message', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const StartupErrorApp());

    expect(find.text('Unable to initialize TripPocket'), findsOneWidget);
    expect(
      find.text('Please check your connection and restart the application.'),
      findsOneWidget,
    );
  });
}
