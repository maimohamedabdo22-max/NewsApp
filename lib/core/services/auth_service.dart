import 'package:newsapp/core/app_imports.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // إنشاء حساب جديد
  Future<UserCredential> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = credential.user!;

    await user.updateDisplayName(fullName.trim());

    // حفظ بيانات المستخدم في Firestore
    await _firestore.collection('users').doc(user.uid).set({
      'fullName': fullName.trim(),
      'email': email.trim(),
      'createdAt': FieldValue.serverTimestamp(),
      'emailVerified': false,
    });

    // إرسال رسالة التفعيل
    await user.sendEmailVerification();

    return credential;
  }

  // تسجيل الدخول
  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = credential.user!;

    // تحديث بيانات المستخدم من Firebase
    await user.reload();

    final currentUser = _auth.currentUser!;

    // منع الدخول إذا الإيميل غير مفعل
    if (!currentUser.emailVerified) {
      await _auth.signOut();
      throw Exception('EMAIL_NOT_VERIFIED');
    }

    return credential;
  }

  // إعادة إرسال رسالة التفعيل
  Future<void> resendVerificationEmail() async {
    final user = _auth.currentUser;

    if (user != null && !user.emailVerified) {
      await user.sendEmailVerification();
    }
  }

  // إعادة تعيين كلمة المرور
  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  // تسجيل الخروج
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // المستخدم الحالي
  User? get currentUser => _auth.currentUser;
}
