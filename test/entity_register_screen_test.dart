import 'package:aoun/screens/users_auth/auth/entity_register_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final option in [
    (role: 'charity', icon: Icons.account_balance, isZakat: false),
    (role: 'zakat', icon: Icons.mosque, isZakat: true),
  ]) {
    testWidgets('${option.role} registration shows the matching design', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(home: EntityRegisterScreen(isZakat: option.isZakat)),
      );

      expect(find.text('إنشاء حساب'), findsOneWidget);
      expect(find.text('أهلاً، يسعدنا وجودك'), findsOneWidget);
      expect(find.byIcon(option.icon), findsOneWidget);
      expect(find.byType(TextField), findsNWidgets(6));
    });
  }

  testWidgets('validates fields and does not submit registration data', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: EntityRegisterScreen(isZakat: true)),
    );

    await tester.ensureVisible(find.text('متابعة'));
    await tester.tap(find.text('متابعة'));
    await tester.pump();

    expect(find.text('أدخل الاسم'), findsOneWidget);
    tester
        .state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger))
        .hideCurrentSnackBar();
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'أحمد');
    await tester.enterText(fields.at(1), 'علي');
    await tester.enterText(fields.at(2), '0791234567');
    await tester.enterText(fields.at(3), 'ahmad@example.com');
    await tester.enterText(fields.at(4), 'Strong1!');
    await tester.enterText(fields.at(5), 'Strong1!');

    await tester.ensureVisible(find.text('متابعة'));
    await tester.tap(find.text('متابعة'));
    await tester.pump();

    final snackBar = tester.widget<SnackBar>(find.byType(SnackBar));
    expect(
      (snackBar.content as Text).data,
      'تم التحقق من البيانات. التسجيل الإلكتروني غير متاح حالياً.',
    );
    expect(find.byType(EntityRegisterScreen), findsOneWidget);
  });
}
