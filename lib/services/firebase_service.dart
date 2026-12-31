import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../firebase_options.dart';
import '../models/permission_model.dart';
import '../models/receiving_record.dart';
import '../models/user_model.dart';

/// Firebase Auth (الدخول) + Cloud Firestore (قاعدة البيانات اللحظية)
class FirebaseService {
  static const _domain = 'dakahlia-werehouse.firebaseapp.com';
  static const adminEmail = 'admin@$_domain';

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _records =>
      _db.collection('records');
  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection('users');
  DocumentReference<Map<String, dynamic>> get _perms =>
      _db.collection('settings').doc('permissions');

  DocumentReference<Map<String, dynamic>> get _sheet =>
      _db.collection('settings').doc('sheet');

  Stream<String> watchSheetUrl() =>
      _sheet.snapshots().map((s) => s.data()?['url'] as String? ?? '');

  /// يحفظ اللينك ثم يقرأه من الخادم للتأكد أنه اتسجل فعلاً
  Future<void> saveSheetUrl(String url) async {
    await _sheet.set({'url': url}).timeout(const Duration(seconds: 15));
    final saved = await _sheet.get(const GetOptions(source: Source.server));
    if (saved.data()?['url'] != url) {
      throw Exception('اللينك لم يُحفظ على الخادم');
    }
  }

  Future<String> idToken() async => (await _auth.currentUser!.getIdToken())!;

  static String emailOf(String username) =>
      '${username.trim().toLowerCase()}@$_domain';

  /// على الويب قد يتأخر استرجاع الجلسة المحفوظة بعد الـ refresh
  Future<String?> restoreSession() async {
    try {
      final user = await _auth
          .authStateChanges()
          .firstWhere((u) => u != null)
          .timeout(const Duration(seconds: 3));
      return user?.uid;
    } on TimeoutException {
      return null;
    }
  }

  Future<String> signIn(String username, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: emailOf(username),
      password: password,
    );
    return cred.user!.uid;
  }

  Future<void> signOut() => _auth.signOut();

  /// يقرأ ملف المستخدم، وينشئ ملف المدير تلقائياً في أول دخول
  Future<AppUser?> loadProfile(String uid) async {
    final snap = await _users.doc(uid).get();
    final data = snap.data();
    if (data != null) return AppUser.fromJson(data);
    if (_auth.currentUser?.email != adminEmail) return null;
    final admin = AppUser(
      id: uid,
      name: 'مدير النظام',
      username: 'admin',
      role: UserRole.manager,
      createdAt: DateTime.now(),
    );
    await _users.doc(uid).set(admin.toJson());
    return admin;
  }

  Stream<AppUser?> watchProfile(String uid) => _users.doc(uid).snapshots().map(
        (s) => s.data() == null ? null : AppUser.fromJson(s.data()!),
      );

  Stream<List<AppUser>> watchUsers() => _users.snapshots().map(
        (s) => s.docs.map((d) => AppUser.fromJson(d.data())).toList(),
      );

  Stream<List<ReceivingRecord>> watchRecords() =>
      _records.orderBy('serialNumber', descending: true).snapshots().map(
            (s) => s.docs
                .map((d) => ReceivingRecord.fromJson(d.data()))
                .toList(),
          );

  Stream<PermissionMatrix> watchPermissions() => _perms.snapshots().map(
        (s) => s.data() == null
            ? PermissionMatrix.defaults()
            : PermissionMatrix.fromJson(s.data()!),
      );

  /// عند التعديل نرسل الأعمدة التي تغيرت فقط، حتى لا يمسح الأمن
  /// ما كتبه المخزن (أو العكس) على نفس السجل
  Future<void> saveRecord(ReceivingRecord record, ReceivingRecord? old) {
    final data = record.toJson();
    if (old != null) {
      final before = old.toJson();
      data.removeWhere((key, value) => before[key] == value);
    }
    return _records.doc(record.id).set(data, SetOptions(merge: true));
  }

  Future<void> deleteRecord(String id) => _records.doc(id).delete();

  Future<void> savePermissions(PermissionMatrix matrix) =>
      _perms.set(matrix.toJson());

  Future<void> updateUser(AppUser user) => _users.doc(user.id).set(user.toJson());

  /// إنشاء حساب عبر نسخة ثانوية حتى لا يخرج المدير من حسابه
  Future<void> createUser(AppUser user, String password) async {
    final app = Firebase.apps.any((a) => a.name == 'userCreator')
        ? Firebase.app('userCreator')
        : await Firebase.initializeApp(
            name: 'userCreator',
            options: firebaseOptions,
          );
    final auth = FirebaseAuth.instanceFor(app: app);
    if (kIsWeb) await auth.setPersistence(Persistence.NONE);
    final cred = await auth.createUserWithEmailAndPassword(
      email: emailOf(user.username),
      password: password,
    );
    try {
      final uid = cred.user!.uid;
      await _users.doc(uid).set(user.copyWith(id: uid).toJson());
    } catch (_) {
      await cred.user!.delete();
      rethrow;
    } finally {
      await auth.signOut();
    }
  }
}
