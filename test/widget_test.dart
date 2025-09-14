// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:business_list_app/features/business/data/repositories/booking_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:business_list_app/main.dart';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:business_list_app/core/utils/hive_init.dart';
import 'package:business_list_app/features/business/data/repositories/business_repository.dart';import 'package:business_list_app/main.dart';

void main() {
  setUpAll(() async {
    WidgetsFlutterBinding.ensureInitialized();
    await initHive();
  });

  testWidgets('MyApp counter increments smoke test', (WidgetTester tester) async {
    final businessRepository = BusinessRepository();
    final bookingRepository = BookingRepository();
    await businessRepository.initHive();
    await bookingRepository.initHive();

    // Build our app and trigger a frame.
    await tester.pumpWidget(MyApp(
      businessRepository: businessRepository,
      bookingRepository: bookingRepository,
    ));

    // Verify that our counter starts at 0.
    expect(find.text('0'), findsOneWidget);
    expect(find.text('1'), findsNothing);

    // Tap the '+' icon and trigger a frame.
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();

    // Verify that our counter has incremented.
    expect(find.text('0'), findsNothing);
    expect(find.text('1'), findsOneWidget);
  });
}
