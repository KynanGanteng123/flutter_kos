import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_kos/pages/kos_detail_page.dart';
import 'package:flutter_kos/pages/login_page.dart';
import 'package:flutter_kos/pages/register_page.dart';
import 'package:flutter_kos/services/profile_service.dart';
import 'package:flutter_kos/widgets/role_guard.dart';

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

  testWidgets(
      'RegisterPage renders name, role dropdown, email, password, confirm, and register button',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: RegisterPage()),
    );

    expect(find.text('Nama'), findsOneWidget);
    expect(find.text('Daftar sebagai'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Register'), findsOneWidget);
    expect(find.text('Konfirmasi Password'), findsOneWidget);
  });

  testWidgets('RoleGuard shows child only for allowed roles',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              RoleGuard(
                role: 'owner',
                allowed: ['owner', 'admin'],
                child: Text('Tambah Kos'),
              ),
              RoleGuard(
                role: 'seeker',
                allowed: ['owner', 'admin'],
                child: Text('Hidden Action'),
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Tambah Kos'), findsOneWidget);
    expect(find.text('Hidden Action'), findsNothing);
  });

  testWidgets('KosDetailPage displays kosId and details',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: KosDetailPage(
          kosId: '3f2a9c1e-0000-0000-0000-000000000000',
          name: 'Kos Melati',
          address: 'Jl. Udayana No. 10',
          price: 850000,
        ),
      ),
    );

    expect(find.text('Kos ID: 3f2a9c1e-0000-0000-0000-000000000000'),
        findsOneWidget);
    expect(find.text('Nama: Kos Melati'), findsOneWidget);
  });

  test('UserProfile.fromMap parses roles correctly', () {
    final owner = UserProfile.fromMap({
      'id': 'u1',
      'email': 'owner@contoh.com',
      'name': 'Budi',
      'role': 'owner',
    });
    expect(owner.isOwner, isTrue);
    expect(owner.isSeeker, isFalse);
    expect(owner.isAdmin, isFalse);

    final seeker = UserProfile.fromMap({'id': 'u2'});
    expect(seeker.role, 'seeker');
    expect(seeker.isSeeker, isTrue);
  });
}
