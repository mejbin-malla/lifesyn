// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifesync/main.dart';

void main() {
  testWidgets('App starts and shows LifeSync splash',
      (WidgetTester tester) async {
    await tester.pumpWidget(MyApp());

    // splash screen should show app name and loading indicator
    expect(find.text('LifeSync'), findsWidgets);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // let splash delay finish and navigate to login state
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.text('Login'), findsWidgets);
  });
}
