import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/main.dart';

void main() {
  testWidgets('shows zero initially', (tester) async {
    await tester.pumpWidget(const CalculatorApp());

    expect(find.byKey(const ValueKey('calculator_display')), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('calculator_display'))).data,
      '0',
    );
  });

  testWidgets('performs addition', (tester) async {
    await tester.pumpWidget(const CalculatorApp());

    await tester.tap(find.text('2').first);
    await tester.tap(find.text('+').first);
    await tester.tap(find.text('3').first);
    await tester.tap(find.text('=').first);
    await tester.pump();

    expect(find.byKey(const ValueKey('calculator_display')), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('calculator_display'))).data,
      '5',
    );
  });
}
