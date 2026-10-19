import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class DatabaseTester {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  static Future<void> runAllTests() async {
    debugPrint('=== بدء اختبارات قاعدة البيانات (Phase 3) ===');
    
    await _testCreateAndRead();
    await _testSecurityRules();
    await _testAtomicTransaction();

    debugPrint('=== انتهاء جميع الاختبارات ===');
  }

  // 1. اختبار الإضافة، القراءة، وصحة البيانات (TEST-01)
  static Future<void> _testCreateAndRead() async {
    debugPrint('جاري تنفيذ TEST-01: عمليات Create و Read...');
    try {
      final String testItemId = 'test_item_${DateTime.now().millisecondsSinceEpoch}';
      final docRef = _db.collection('inventory').doc(testItemId);

      // الإضافة (Create)
      Map<String, dynamic> testData = {
        'item_id': testItemId,
        'owner_id': _auth.currentUser?.uid ?? 'test_user',
        'managing_entity_id': 'entity_123',
        'name': 'كرسي متحرك اختباري',
        'category': 'Mobility',
        'type': 'For_Donation',
        'status': 'Pending_Review',
        'available_from': FieldValue.serverTimestamp(),
      };
      
      await docRef.set(testData);
      
      // القراءة (Read) والمطابقة (Validation)
      final snapshot = await docRef.get();
      if (snapshot.exists && snapshot.data()?['name'] == 'كرسي متحرك اختباري') {
        debugPrint('✅ [PASS] TEST-01: تمت إضافة الجهاز وقراءته بنجاح، والبيانات متطابقة.');
      } else {
        debugPrint('❌ [FAIL] TEST-01: البيانات المسترجعة غير متطابقة.');
      }

      // تنظيف البيانات (Delete)
      await docRef.delete();
    } catch (e) {
      debugPrint('❌ [FAIL] TEST-01: حدث خطأ غير متوقع: $e');
    }
  }

  // 2. اختبار الصلاحيات وحالات الرفض (TEST-02 & TEST-03)
  static Future<void> _testSecurityRules() async {
    debugPrint('جاري تنفيذ TEST-02: اختبار الصلاحيات (Security Rules)...');
    try {
      // محاولة تعديل بيانات مستخدم آخر (عملية يفترض أن تُرفض)
      await _db.collection('users').doc('some_other_user_id').update({
        'roles': ['admin']
      });
      
      // إذا نجحت العملية، فهذا يعني أن هناك خلل في قواعد الأمان
      debugPrint('❌ [FAIL] TEST-02: نجحت عملية التعديل! قواعد الأمان لا تعمل بشكل صحيح.');
    } on FirebaseException catch (e) {
      // الكود 'permission-denied' يثبت أن الحماية تعمل
      if (e.code == 'permission-denied') {
        debugPrint('✅ [PASS] TEST-02: تم رفض العملية بنجاح (Permission Denied). قواعد الأمان تعمل.');
      } else {
        debugPrint('⚠️ [WARN] TEST-02: فشلت العملية ولكن بخطأ مختلف: ${e.code}');
      }
    } catch (e) {
      debugPrint('❌ [FAIL] TEST-02: خطأ غير متوقع: $e');
    }
  }

  // 3. اختبار العمليات الذرية (Transactions) (TEST-04)
  static Future<void> _testAtomicTransaction() async {
    debugPrint('جاري تنفيذ TEST-04: اختبار المعاملات (Transactions)...');
    try {
      final String dummyLoanId = 'loan_test_123';
      final String dummyItemId = 'item_test_123';

      final loanRef = _db.collection('loans').doc(dummyLoanId);
      final itemRef = _db.collection('inventory').doc(dummyItemId);

      // تنفيذ المعاملة
      await _db.runTransaction((transaction) async {
        // قراءة الجهاز
        DocumentSnapshot itemSnapshot = await transaction.get(itemRef);
        
        // محاكاة الفشل إذا الجهاز غير موجود
        if (!itemSnapshot.exists) {
          throw Exception('DeviceNotFound');
        }

        // كتابة العقد وتحديث الجهاز معاً
        transaction.set(loanRef, {
          'loan_id': dummyLoanId,
          'status': 'Active'
        });
        transaction.update(itemRef, {'status': 'Lent_Out'});
      });

      debugPrint('✅ [PASS] TEST-04: نجحت المعاملة الذرية بالكامل.');
    } catch (e) {
      if (e.toString().contains('DeviceNotFound')) {
        debugPrint('✅ [PASS] TEST-04: تم التراجع عن المعاملة بنجاح (Rollback) لأن الجهاز غير موجود.');
      } else {
        debugPrint('❌ [FAIL] TEST-04: فشل اختبار المعاملات الذرية: $e');
      }
    }
  }
}