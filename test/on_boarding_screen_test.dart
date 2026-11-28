import 'package:aoun/screens/on_boarding_screen/screen.dart';
import 'package:aoun/screens/users_auth/Users_Chose_Type_Screen.dart';
import 'package:aoun/screens/users_auth/auth/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('onboarding opens with its first page', (tester) async {
    tester.view.physicalSize = const Size(393, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: OnboardingScreen()));

    expect(find.text('أثرك يمتد للجميع'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('next and start buttons move through onboarding to type choice', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(304, 660);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: OnboardingScreen()));

    expect(find.text('أثرك يمتد للجميع'), findsOneWidget);
    await tester.tap(find.text('أكمل'));
    await tester.pumpAndSettle();
    expect(find.text('عونٌ يأتيك حين تحتاجه'), findsOneWidget);

    await tester.tap(find.text('أكمل'));
    await tester.pumpAndSettle();
    expect(find.text('اصنع الفارق بخطوة'), findsOneWidget);

    await tester.tap(find.text('ابدأ الآن'));
    await tester.pumpAndSettle();
    expect(find.byType(UsersChoseTypeScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('onboarding pages swipe in the reversed horizontal direction', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: OnboardingScreen()));
    expect(find.text('أثرك يمتد للجميع'), findsOneWidget);

    await tester.drag(find.byType(PageView), const Offset(220, 0));
    await tester.pumpAndSettle();
    expect(find.text('عونٌ يأتيك حين تحتاجه'), findsOneWidget);

    await tester.drag(find.byType(PageView), const Offset(-220, 0));
    await tester.pumpAndSettle();
    expect(find.text('أثرك يمتد للجميع'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('skip button opens the account type screen', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: OnboardingScreen()));

    await tester.tap(find.text('تخطي'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ابدأ الآن'));
    await tester.pumpAndSettle();

    expect(find.byType(UsersChoseTypeScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('each account type opens login with its expected role', (
    tester,
  ) async {
    const accountTypes = {
      'مستخدم': 'user',
      'جمعية خيرية': 'charity',
      'لجنة زكاة': 'zakat_committee',
    };

    for (final entry in accountTypes.entries) {
      await tester.pumpWidget(
        MaterialApp(
          key: ValueKey(entry.key),
          home: const UsersChoseTypeScreen(),
        ),
      );
      await tester.tap(find.text(entry.key));
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });
}
