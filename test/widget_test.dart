import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resume_tracker/main.dart';

void main() {
  testWidgets('App launches successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const ResumeTrackerApp());
    expect(find.text('ResumeTracker'), findsOneWidget);
  });
}
