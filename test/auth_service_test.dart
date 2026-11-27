import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aoun/services/auth_service.dart';

void main() {
  group('AuthService role routes', () {
    test('routes charity and zakat roles to their dashboards', () {
      expect(AuthService.routeForRole('charity'), '/charity-dashboard');
      expect(AuthService.routeForRole('zakat_committee'), '/zakat-dashboard');
    });

    test('keeps non-organization roles on the user home screen', () {
      expect(AuthService.routeForRole('user'), '/home');
      expect(AuthService.routeForRoles(['admin']), '/home');
    });

    test('rejects missing or conflicting organization roles', () {
      expect(() => AuthService.routeForRoles([]), throwsStateError);
      expect(
        () => AuthService.routeForRoles(['charity', 'zakat_committee']),
        throwsStateError,
      );
    });
  });

  group('AuthService user-facing messages', () {
    test('translates login and registration authentication errors', () {
      expect(
        AuthService.loginErrorMessage(
          FirebaseAuthException(code: 'wrong-password'),
        ),
        'البريد الإلكتروني أو كلمة المرور غير صحيحة',
      );
      expect(
        AuthService.registrationErrorMessage(
          FirebaseAuthException(code: 'email-already-in-use'),
        ),
        'البريد الإلكتروني مستخدم بالفعل.',
      );
    });

    test('translates Firestore permission errors', () {
      expect(
        AuthService.registrationErrorMessage(
          FirebaseException(
            plugin: 'cloud_firestore',
            code: 'permission-denied',
          ),
        ),
        'تعذر حفظ بيانات الحساب بسبب صلاحيات قاعدة البيانات. يرجى التحقق من قواعد Firestore.',
      );
    });

    test('provides auth form validation messages from the service', () {
      expect(
        AuthService.validateLoginIdentifier(''),
        'أدخل البريد الإلكتروني أو رقم الهاتف',
      );
      expect(AuthService.validateRegistrationName(' '), 'أدخل الاسم');
      expect(
        AuthService.validatePasswordConfirmation('different', 'password'),
        'كلمتا المرور غير متطابقتين',
      );
    });
  });
}
