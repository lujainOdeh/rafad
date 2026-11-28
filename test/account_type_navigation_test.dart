import 'package:aoun/screens/users_auth/Users_Chose_Type_Screen.dart';
import 'package:aoun/screens/users_auth/Zakat_Charity_login_screen.dart';
import 'package:aoun/screens/users_auth/auth/entity_register_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final option in [
    (role: 'charity', title: 'تسجيل دخول الجمعية الخيرية', isZakat: false),
    (role: 'zakat_committee', title: 'تسجيل دخول لجنة الزكاة', isZakat: true),
  ]) {
    testWidgets('selecting ${option.role} opens its entity login', (
      tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: UsersChoseTypeScreen()));

      await tester.tap(
        find.byKey(ValueKey<String>('account-type-${option.role}')),
      );
      await tester.pumpAndSettle();

      expect(find.byType(EntityLoginScreen), findsOneWidget);
      expect(find.text(option.title), findsOneWidget);
      expect(
        tester
            .widget<EntityLoginScreen>(find.byType(EntityLoginScreen))
            .isZakat,
        option.isZakat,
      );

      await tester.tap(find.text('إنشاء حساب'));
      await tester.pumpAndSettle();

      expect(find.byType(EntityRegisterScreen), findsOneWidget);
      expect(
        tester
            .widget<EntityRegisterScreen>(find.byType(EntityRegisterScreen))
            .isZakat,
        option.isZakat,
      );

      Navigator.of(tester.element(find.byType(EntityRegisterScreen))).pop();
      await tester.pumpAndSettle();

      expect(find.byType(EntityLoginScreen), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_forward));
      await tester.pumpAndSettle();

      expect(find.byType(UsersChoseTypeScreen), findsOneWidget);
    });
  }
}
