import 'package:aoun/screens/auth/login_screen.dart';
import 'package:aoun/screens/on_boarding_screen/screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('onboarding card follows the specified dimensions', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: OnBoardingScreen()));

    final cardRect = tester.getRect(
      find.byKey(const ValueKey('onboarding-card')),
    );
    expect(cardRect.width, 345);
    expect(cardRect.height, 650);
    expect(cardRect.top, 80);
    expect(cardRect.left, 24);
    expect(tester.takeException(), isNull);
  });

  testWidgets('next and start buttons move through onboarding to login', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(304, 660);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: OnBoardingScreen()));

    expect(find.text('أثرك يمتد للجميع'), findsOneWidget);
    await tester.tap(find.byTooltip('التالي'));
    await tester.pumpAndSettle();
    expect(find.text('عون يأتيك حين تحتاجه'), findsOneWidget);

    await tester.tap(find.byTooltip('التالي'));
    await tester.pumpAndSettle();
    expect(find.text('اصنع التغيير بخطوة'), findsOneWidget);

    await tester.tap(find.text('ابدأ الآن'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('onboarding pages swipe in the reversed horizontal direction', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: OnBoardingScreen()));
    expect(find.text('أثرك يمتد للجميع'), findsOneWidget);

    await tester.drag(find.byType(PageView), const Offset(-220, 0));
    await tester.pumpAndSettle();
    expect(find.text('عون يأتيك حين تحتاجه'), findsOneWidget);

    await tester.drag(find.byType(PageView), const Offset(220, 0));
    await tester.pumpAndSettle();
    expect(find.text('أثرك يمتد للجميع'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('skip button opens the login screen', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: OnBoardingScreen()));

    await tester.tap(find.text('تخطي'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('login form validates required fields without submitting', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

    await tester.tap(find.text('تسجيل الدخول'));
    await tester.pump();

    expect(find.text('أدخل بريداً إلكترونياً صحيحاً'), findsOneWidget);
    expect(find.text('أدخل كلمة المرور'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
