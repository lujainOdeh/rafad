import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthRoleMismatchException implements Exception {}

class AuthService {
  static const String userRole = 'user';
  static const String zakatRole = 'zakat_committee';
  static const String charityRole = 'charity';

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<User?> get userStatus => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  static String loginErrorMessage(Object error) {
    if (error is AuthRoleMismatchException) {
      return 'نوع الحساب المختار لا يطابق نوع الحساب المسجل.';
    }

    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          return 'البريد الإلكتروني أو كلمة المرور غير صحيحة';
        case 'invalid-email':
          return 'البريد الإلكتروني المدخل غير صالح.';
        case 'too-many-requests':
          return 'تم حظر الطلبات مؤقتاً لكثرة المحاولات الخاطئة. يرجى المحاولة لاحقاً.';
      }
    }

    if (error is FirebaseException && error.code == 'permission-denied') {
      return 'تعذر التحقق من نوع الحساب بسبب صلاحيات قاعدة البيانات. يرجى التحقق من قواعد Firestore.';
    }
    if (error is StateError) {
      return 'تعذر تحديد نوع الحساب. يرجى التواصل مع الدعم.';
    }

    final errorText = error.toString().toLowerCase();
    if (errorText.contains('unusual activity') ||
        errorText.contains('blocked all requests') ||
        errorText.contains('too-many-requests')) {
      return 'تم حظر الطلبات مؤقتاً لكثرة المحاولات الخاطئة. يرجى المحاولة لاحقاً.';
    }
    if (errorText.contains('wrong-password') ||
        errorText.contains('invalid-credential') ||
        errorText.contains('user-not-found')) {
      return 'البريد الإلكتروني أو كلمة المرور غير صحيحة';
    }
    return 'حدث خطأ أثناء تسجيل الدخول';
  }

  static String registrationErrorMessage(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'weak-password':
          return 'كلمة المرور يجب أن تكون 8 أحرف على الأقل، وتحتوي على حرف كبير واحد على الأقل، ورقم واحد على الأقل، وحرف خاص واحد على الأقل.';
        case 'invalid-email':
          return 'البريد الإلكتروني المدخل غير صالح.';
        case 'email-already-in-use':
          return 'البريد الإلكتروني مستخدم بالفعل.';
        case 'too-many-requests':
          return 'تم حظر الطلبات مؤقتاً لكثرة المحاولات الخاطئة. يرجى المحاولة لاحقاً.';
      }
    }

    if (error is FirebaseException && error.code == 'permission-denied') {
      return 'تعذر حفظ بيانات الحساب بسبب صلاحيات قاعدة البيانات. يرجى التحقق من قواعد Firestore.';
    }
    return 'حدث خطأ أثناء إنشاء الحساب';
  }

  static String? validateLoginIdentifier(String? value) {
    final input = value?.trim() ?? '';
    if (input.isEmpty) return 'أدخل البريد الإلكتروني أو رقم الهاتف';
    if (input.contains('@')) return _validateEmailFormat(input);
    if (input.length < 7) return 'أدخل رقم هاتف صحيح';
    return null;
  }

  static String? validateRegistrationName(String? value) {
    return value == null || value.trim().isEmpty ? 'أدخل الاسم' : null;
  }

  static String? validatePhone(String? value) {
    return value == null || value.trim().length < 7
        ? 'أدخل رقم هاتف صحيح'
        : null;
  }

  static String? validateAccountRole(String? role) {
    return role == null ? 'اختر نوع الحساب' : null;
  }

  static String? validateRegistrationEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'أدخل البريد الإلكتروني';
    return _validateEmailFormat(email);
  }

  static String? validatePassword(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'الرجاء إدخال كلمة المرور';
    }
    if (value.length < 6) {
      return 'كلمة المرور يجب أن تكون 6 أحرف أو أرقام على الأقل';
    }
    return null;
  }

  static String? validatePasswordConfirmation(
    String? confirmation,
    String password,
  ) {
    return confirmation != password ? 'كلمتا المرور غير متطابقتين' : null;
  }

  static String? _validateEmailFormat(String value) {
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    return emailRegex.hasMatch(value)
        ? null
        : 'البريد الإلكتروني غير صالح';
  }

  static String routeForRole(String role) {
    switch (role) {
      case charityRole:
        return '/charity-dashboard';
      case zakatRole:
        return '/zakat-dashboard';
      default:
        return '/home';
    }
  }

  static String routeForRoles(
    List<String> roles, {
    String? expectedRole,
  }) {
    if (roles.isEmpty) {
      throw StateError('The user profile does not contain any roles.');
    }
    if (roles.contains(charityRole) && roles.contains(zakatRole)) {
      throw StateError('The user profile contains conflicting organization roles.');
    }
    if (expectedRole != null && !roles.contains(expectedRole)) {
      throw AuthRoleMismatchException();
    }
    if (expectedRole != null) return routeForRole(expectedRole);

    if (roles.contains(charityRole)) return routeForRole(charityRole);
    if (roles.contains(zakatRole)) return routeForRole(zakatRole);
    return '/home';
  }

  Future<String> getPostAuthRoute({String? expectedRole}) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('There is no signed-in user.');
    }

    final profile = await _db.collection('users').doc(user.uid).get();
    final roles = profile.data()?['roles'];
    if (!profile.exists ||
        roles is! List ||
        roles.any((role) => role is! String)) {
      throw StateError('The user profile does not contain valid roles.');
    }

    return routeForRoles(
      roles.cast<String>(),
      expectedRole: expectedRole,
    );
  }

  Future<UserCredential?> signUpWithEmailAndPassword({
    required String email,
    required String password,
    required String fullName,
    required String phone,
    required String role,
  }) async {
    User? user;
    try {
      // Password strength validation
      if (password.length < 8 ||
          !password.contains(RegExp(r'[A-Z]')) ||
          !password.contains(RegExp(r'[0-9]')) ||
          !password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) {
        throw FirebaseAuthException(
          code: 'weak-password',
          message: 'Password must be at least 8 characters long, contain at least one uppercase letter, one number, and one special character.',
        );
      }

      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      user = result.user;

      if (user != null) {
        try {
          await _db.collection('users').doc(user.uid).set({
            'uid': user.uid,
            'full_name': fullName,
            'email': email,
            'phone': phone,
            'roles': [role],
            'account_status': 'Active',
            'created_at': FieldValue.serverTimestamp(),
          });
        } catch (firestoreError) {
          await user.delete();
          rethrow;
        }
      }

      return result;
    } catch (e) {
      if (user != null && _auth.currentUser != null) {
        try {
          await user.delete();
        } catch (_) {}
      }
      rethrow;
    }
  }

  Future<UserCredential?> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    return await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

}
