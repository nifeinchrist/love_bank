import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:love_bank/screens/login_screen.dart';
import 'package:love_bank/screens/signup_screen.dart';
import 'package:love_bank/screens/transfer_screen.dart';

void main() {
  testWidgets('Login screen renders', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

    expect(find.text('Love Bank'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Forgot Password?'), findsOneWidget);
  });

  testWidgets('Signup screen renders', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: SignupScreen()));

    expect(find.text('Join Love Bank ❤️'), findsOneWidget);
    expect(find.text('Create Account'), findsWidgets);
  });

  testWidgets('Transfer screen switches between P2P and External demo', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: TransferScreen()));

    expect(find.text('Instant Love Bank Transfer'), findsOneWidget);
    expect(find.text('Recipient Love Bank Email'), findsOneWidget);

    await tester.tap(find.text('External (Demo)'));
    await tester.pumpAndSettle();

    expect(find.text('Make a Demo Bank Transfer'), findsOneWidget);
    expect(find.text('Account Number'), findsOneWidget);
  });
}
