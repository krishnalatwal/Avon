import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:avon/main.dart';
import 'package:avon/screens/login/login_screen.dart';
import 'package:avon/widgets/aven_checkbox_row.dart';

void main() {
  testWidgets('Registration screen renders core fields', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(AvonApp(firebaseAuth: MockFirebaseAuth()));

    expect(find.text('Avon'), findsOneWidget);
    expect(find.text('Create your account'), findsOneWidget);
    expect(find.text('Full name'), findsOneWidget);
    expect(find.text('Email address'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Create account'), findsOneWidget);
  });

  testWidgets('Shows validation errors on empty submit', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(AvonApp(firebaseAuth: MockFirebaseAuth()));

    await tester.ensureVisible(find.text('Create account'));
    await tester.tap(find.text('Create account'));
    await tester.pump();

    expect(find.text('Full name is required'), findsOneWidget);
    expect(find.text('Email address is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);
    expect(find.text('You must accept the terms to continue'), findsOneWidget);
  });

  testWidgets('Password visibility toggle switches obscureText', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(AvonApp(firebaseAuth: MockFirebaseAuth()));

    final passwordFieldFinder = find
        .widgetWithText(TextFormField, 'Create a password')
        .first;
    final editableTextFinder = find.descendant(
      of: passwordFieldFinder,
      matching: find.byType(EditableText),
    );

    expect(tester.widget<EditableText>(editableTextFinder).obscureText, isTrue);

    await tester.ensureVisible(find.byIcon(Icons.visibility_outlined).first);
    await tester.tap(find.byIcon(Icons.visibility_outlined).first);
    await tester.pump();

    expect(
      tester.widget<EditableText>(editableTextFinder).obscureText,
      isFalse,
    );
  });

  testWidgets('Navigates to home screen on valid submit', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(AvonApp(firebaseAuth: MockFirebaseAuth()));

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Your name').first,
      'Test User',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'you@example.com').first,
      'test@avon.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Create a password').first,
      'password123',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Re-enter your password').first,
      'password123',
    );
    await tester.ensureVisible(find.byType(AvenCheckboxRow).first);
    final checkboxTopLeft = tester.getTopLeft(
      find.byType(AvenCheckboxRow).first,
    );
    await tester.tapAt(checkboxTopLeft + const Offset(12, 12));
    await tester.pump();

    expect(find.byIcon(Icons.check), findsOneWidget);

    await tester.ensureVisible(find.text('Create account'));
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();

    expect(find.text('Full name is required'), findsNothing);
    expect(find.text('Email address is required'), findsNothing);
    expect(find.text('Password is required'), findsNothing);
    expect(find.text('You must accept the terms to continue'), findsNothing);
    // The full name is saved as the Firebase display name, so Home
    // greets by name; the auth gate rebuilds to Home on its own.
    expect(find.text('Welcome, Test User!'), findsOneWidget);
    expect(find.textContaining('test@avon.com'), findsOneWidget);
  });

  testWidgets('Auth gate shows Home when already signed in', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      AvonApp(firebaseAuth: MockFirebaseAuth(signedIn: true)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Create your account'), findsNothing);
    expect(find.text('Log out'), findsOneWidget);
  });

  testWidgets('Auth gate shows Registration when signed out', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(AvonApp(firebaseAuth: MockFirebaseAuth()));
    await tester.pumpAndSettle();

    expect(find.text('Create your account'), findsOneWidget);
    expect(find.text('Log out'), findsNothing);
  });

  testWidgets('Login screen opens and validates empty submit', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(AvonApp(firebaseAuth: MockFirebaseAuth()));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Log in'));
    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(
      find.widgetWithText(ElevatedButton, 'Log in'),
      findsOneWidget,
    );

    await tester.tap(find.widgetWithText(ElevatedButton, 'Log in'));
    await tester.pump();

    expect(find.text('Email address is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);
  });

  testWidgets('Login screen renders on its own', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: LoginScreen(auth: MockFirebaseAuth())),
    );

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Email address'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Forgot password?'), findsOneWidget);
    expect(find.text('Create one'), findsOneWidget);
  });

  testWidgets('Phone tab switches to the phone flow', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(AvonApp(firebaseAuth: MockFirebaseAuth()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Phone'));
    await tester.pump();

    expect(find.text('Send verification code'), findsOneWidget);
    expect(find.text('Phone number'), findsOneWidget);
    expect(find.text('Email address'), findsNothing);
    expect(find.text('Password'), findsNothing);
  });
}
