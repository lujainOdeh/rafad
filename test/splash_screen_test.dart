import 'package:aoun/screens/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('splash screen fits the reference phone layout and animates', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(296, 644);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: SplashScreen()));

    expect(find.text('زَفَد'), findsOneWidget);
    expect(find.text('Rafad'), findsOneWidget);
    expect(find.text('جاري التحميل'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pump(const Duration(seconds: 2));
    expect(tester.takeException(), isNull);
  });
}
