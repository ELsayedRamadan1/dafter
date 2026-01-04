// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:dafter/main.dart';
import 'package:dafter/services/db_service.dart';

void main() {
  testWidgets('HomeScreen loads with title and FAB', (WidgetTester tester) async {
    // Initialize Hive for tests
    await Hive.initFlutter();

    // Initialize DbService (register adapters and open boxes)
    await DbService.init();

    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that the app bar title is present.
    expect(find.text('دفتر المحل'), findsOneWidget);

    // Verify that the floating action button is present (by icon).
    expect(find.byIcon(Icons.add), findsOneWidget);
  });
}
