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

    test('requires the selected type to match a stored role', () {
      expect(
        AuthService.routeForRoles(['user'], expectedRole: 'user'),
        '/home',
      );
      expect(
        AuthService.routeForRoles(['user', 'charity'], expectedRole: 'user'),
        '/home',
      );
      expect(
        AuthService.routeForRoles(['charity'], expectedRole: 'charity'),
        '/charity-dashboard',
      );
      expect(
        AuthService.routeForRoles([
          'zakat_committee',
        ], expectedRole: 'zakat_committee'),
        '/zakat-dashboard',
      );
      expect(
        () => AuthService.routeForRoles([
          'zakat_committee',
        ], expectedRole: 'charity'),
        throwsA(isA<AuthRoleMismatchException>()),
      );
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
      expect(
        AuthService.registrationErrorMessage(
          FirebaseAuthException(code: 'weak-password'),
        ),
        'كلمة المرور يجب أن تكون 8 أحرف على الأقل، وتحتوي على حرف كبير واحد على الأقل، ورقم واحد على الأقل، وحرف خاص واحد على الأقل.',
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
      expect(
        AuthService.validateRegistrationEmail('invalid'),
        'البريد الإلكتروني غير صالح',
      );
      expect(AuthService.validatePhone('123'), 'أدخل رقم هاتف صحيح');
    });
  });
}
