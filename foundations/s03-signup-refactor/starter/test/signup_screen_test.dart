// A behaviour test that must keep passing through every refactoring step.
// It only uses what the user sees: labels, buttons and messages.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:signup_refactor/signup_screen.dart';

Future<void> fill(WidgetTester tester, {String name = 'Asha', String email = 'asha@example.com', String password = 'Secret123'}) async {
  await tester.enterText(find.widgetWithText(TextField, 'Name'), name);
  await tester.enterText(find.widgetWithText(TextField, 'Email'), email);
  await tester.enterText(find.widgetWithText(TextField, 'Password'), password);
}

void main() {
  testWidgets('shows validation messages for bad input', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SignupScreen()));
    await fill(tester, name: 'A', email: 'nope', password: 'short');
    await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
    await tester.pump();
    expect(find.text('Name is too short'), findsOneWidget);
    expect(find.text('Enter a valid email'), findsOneWidget);
    expect(find.text('At least 8 characters'), findsOneWidget);
    expect(find.text('Please accept the terms'), findsOneWidget);
  });

  testWidgets('a taken email shows a message', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SignupScreen()));
    await fill(tester, email: 'taken@example.com');
    await tester.tap(find.text('I accept the terms'));
    await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
    await tester.pumpAndSettle();
    expect(find.text('That email already has an account'), findsOneWidget);
  });

  testWidgets('a good signup welcomes the user', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SignupScreen()));
    await fill(tester);
    await tester.tap(find.text('I accept the terms'));
    await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome, Asha!'), findsOneWidget);
  });
}
