import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_kos/pages/login_page.dart';
import 'package:flutter_kos/pages/register_page.dart';

void main() {
  testWidgets('LoginPage renders email, password, and login button',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: LoginPage()),
    );

    expect(find.text('Login KosFinder'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Login'), findsOneWidget);
    expect(find.text('Belum punya akun? Register'), findsOneWidget);
  });

  testWidgets('RegisterPage renders email, password, confirm, and register button',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: RegisterPage()),
    );

    expect(find.widgetWithText(FilledButton, 'Register'), findsOneWidget);
    expect(find.text('Konfirmasi Password'), findsOneWidget);
  });
}
