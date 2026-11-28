import 'package:aoun/screens/users_auth/auth_shared_widgets.dart';
import 'package:aoun/screens/users_auth/login_screen.dart';
import 'package:aoun/screens/users_auth/register_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('login screen uses the selected account design', (tester) async {
    const loginTitles = {
      'user': 'تسجيل الدخول',
      'charity': 'تسجيل دخول الجمعية الخيرية',
      'zakat_committee': 'تسجيل دخول لجنة الزكاة',
    };

    for (final entry in loginTitles.entries) {
      await tester.pumpWidget(
        MaterialApp(
          key: ValueKey<String>(entry.key),
          home: LoginScreen(expectedRole: entry.key),
        ),
      );
      await tester.pump();

      expect(find.text(entry.value), findsOneWidget);
      expect(find.byType(RafadInputField), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('registration screen shows the reference form fields', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: RegisterScreen()));
    await tester.pump();

    expect(find.text('إنشاء حساب'), findsOneWidget);
    expect(find.byType(RafadInputField), findsNWidgets(6));
    expect(find.text('متابعة'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('auth screens fit the compact reference canvas', (tester) async {
    tester.view.physicalSize = const Size(193, 409);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final screens = <Widget>[
      const LoginScreen(expectedRole: 'user'),
      const LoginScreen(expectedRole: 'charity'),
      const LoginScreen(expectedRole: 'zakat_committee'),
      const RegisterScreen(),
    ];

    for (var index = 0; index < screens.length; index++) {
      await tester.pumpWidget(
        MaterialApp(key: ValueKey<int>(index), home: screens[index]),
      );
      await tester.pump();

      final buttonRect = tester.getRect(find.byType(ElevatedButton));
      expect(buttonRect.width, lessThan(193));
      expect(buttonRect.left, greaterThanOrEqualTo(0));
      expect(buttonRect.right, lessThanOrEqualTo(193));
      expect(tester.takeException(), isNull);
    }
  });
}
