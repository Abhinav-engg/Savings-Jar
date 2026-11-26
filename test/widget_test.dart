import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:savings_jar/main.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Shows AskName screen when savedName is null', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Hey Buddy!'), findsOneWidget);
    expect(find.text('Wanna tell me your name?'), findsOneWidget);
  });

  testWidgets('Shows HomeScreen and handles add, withdraw, and goal updates',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp(savedName: 'Alex'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome, Alex!'), findsOneWidget);
    expect(find.text('₹0'), findsNWidgets(2));

    // Add money
    await tester.enterText(find.byType(TextField), '500');
    await tester.tap(find.text('+ Add Money'));
    await tester.pumpAndSettle();

    expect(find.text('₹500'), findsOneWidget);
    expect(find.text('Added to jar'), findsOneWidget);
    expect(find.text('+₹500'), findsOneWidget);

    // Prevent withdrawing more than current savings
    await tester.enterText(find.byType(TextField), '700');
    await tester.tap(find.text('- Withdraw'));
    await tester.pumpAndSettle();

    expect(find.text('Insufficient savings'), findsOneWidget);
    expect(find.text('₹500'), findsOneWidget);
    expect(find.text('Withdrawn'), findsNothing);

    // Valid withdrawal
    await tester.enterText(find.byType(TextField), '200');
    await tester.tap(find.text('- Withdraw'));
    await tester.pumpAndSettle();

    expect(find.text('₹300'), findsOneWidget);
    expect(find.text('Withdrawn'), findsOneWidget);
    expect(find.text('-₹200'), findsOneWidget);

    // Set goal
    await tester.tap(find.byIcon(Icons.edit));
    await tester.pumpAndSettle();

    expect(find.text('Set New Goal'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, '1000');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('₹1000'), findsOneWidget);
  });
}
