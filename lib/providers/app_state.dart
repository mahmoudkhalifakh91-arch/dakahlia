import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../core/constants/record_fields.dart';
import '../models/permission_model.dart';
import '../models/receiving_record.dart';
import '../models/user_model.dart';
import '../services/firebase_service.dart';
import '../services/notifier_stub.dart'
    if (dart.library.js_interop) '../services/notifier_web.dart' as notifier;
import '../services/sheet_service.dart';

class AppState extends ChangeNotifier {
  final FirebaseService _cloud = FirebaseService();
  final List<StreamSubscription<Object?>> _subs = [];

  bool _isInitialized = false;
  bool _isSyncing = false;
  String? _lastSyncMessage;
  String? _lastError;
  DateTime? _lastSyncTime;
  String _sheetUrl = '';
  Timer? _sheetTimer;
  Set<String>? _knownPending;
  List<List<String>> _items = [];

  List<List<String>> get items => _items;

  Set<String> get vehicleTypes => {
        for (final r in _records)
          if (r.vehicleType.isNotEmpty) r.vehicleType,
      };

  Future<String?> loadItems() async {
    if (!isSheetLinked) return 'Google Sheet غير مربوط';
    try {
      _items = await SheetService.fetchItems(_sheetUrl, await _cloud.idToken());
      notifyListeners();
      return null;
    } catch (e) {
      return 'تعذر تحميل الأصناف: $e';
    }
  }

  static final messengerKey = GlobalKey<ScaffoldMessengerState>();

  /// التسجيلات المطلوب من قسم المستخدم إكمالها (الأقدم أولاً)
  List<ReceivingRecord> get pendingRecords => _records
      .where((r) => switch (currentRole) {
            UserRole.warehouse => r.isPendingWarehouse,
            UserRole.security => r.isPendingSecurity,
            _ => false,
          })
      .toList()
      .reversed
      .toList();

  void enableNotifications() => notifier.requestPermission();

  String pendingTitle(ReceivingRecord r) {
    final from = currentRole == UserRole.security ? 'المخازن' : 'الأمن';
    return '$from سجل سيارة ${r.vehicleNumber} بالخامة ${r.itemName}';
  }

  void _notifyNewPending() {
    final pending = pendingRecords;
    for (final r in pending) {
      if (r.createdByRole == currentRole.name) continue;
      if (!(_knownPending?.contains(r.id) ?? true)) {
        final text = '${pendingTitle(r)} — ادخل كمل البيانات';
        notifier.show('تسجيلة جديدة', text);
        messengerKey.currentState?.showSnackBar(
          SnackBar(content: Text(text), duration: const Duration(seconds: 10)),
        );
      }
    }
    _knownPending = {...?_knownPending, ...pending.map((r) => r.id)};
  }

  AppUser? _currentUser;
  List<AppUser> _users = [];
  List<ReceivingRecord> _records = [];
  PermissionMatrix _permissions = PermissionMatrix.defaults();

  // فلاتر البحث
  String _searchQuery = '';
  String _statusFilter = 'الكل';
  String _shiftFilter = 'الكل';

  bool get isInitialized => _isInitialized;
  bool get isSyncing => _isSyncing;
  String? get lastSyncMessage => _lastSyncMessage;
  String? get lastError => _lastError;
  DateTime? get lastSyncTime => _lastSyncTime;
  String get sheetUrl => _sheetUrl;
  bool get isSheetLinked => _sheetUrl.isNotEmpty;

  AppUser? get currentUser => _currentUser;
  UserRole get currentRole => _currentUser?.role ?? UserRole.security;
  List<AppUser> get users => List.unmodifiable(_users);
  List<ReceivingRecord> get allRecords => List.unmodifiable(_records);
  PermissionMatrix get permissions => _permissions;

  String get searchQuery => _searchQuery;
  String get statusFilter => _statusFilter;
  String get shiftFilter => _shiftFilter;

  Future<void> init() async {
    if (_isInitialized) return;
    // لا نسجل الخروج بسبب تأخر الشبكة، بل نعيد المحاولة
    final uid = await _cloud.restoreSession();
    for (var attempt = 0; uid != null && attempt < 4; attempt++) {
      try {
        await _startSession(uid);
        break;
      } catch (e) {
        _lastError = 'تعذر تحميل الحساب: $e';
        await Future<void>.delayed(const Duration(seconds: 2));
      }
    }
    _isInitialized = true;
    notifyListeners();
  }

  // ===== المصادقة =====
  Future<String?> login(String username, String password) async {
    try {
      final uid = await _cloud.signIn(username, password);
      return await _startSession(uid);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'network-request-failed') return 'لا يوجد اتصال بالإنترنت';
      if (e.code == 'too-many-requests') return 'محاولات كثيرة، انتظر قليلاً';
      return 'اسم المستخدم أو كلمة المرور غير صحيحة';
    } catch (e) {
      await _cloud.signOut();
      return 'تعذر تحميل بيانات الحساب: $e';
    }
  }

  Future<String?> _startSession(String uid) async {
    final user = await _cloud.loadProfile(uid);
    if (user == null || !user.isActive) {
      await _cloud.signOut();
      return 'هذا الحساب موقوف أو غير مسجل، تواصل مع المدير';
    }
    _currentUser = user;
    _users = [user];
    _listen(_cloud.watchRecords(), (v) {
      _records = v;
      _notifyNewPending();
    });
    _listen(_cloud.watchPermissions(), (v) => _permissions = v);
    _listen(_cloud.watchSheetUrl(), (v) {
      _sheetUrl = v;
      if (v.isNotEmpty) loadItems();
    });
    if (user.role == UserRole.manager) {
      _listen(_cloud.watchUsers(), (v) => _users = v);
    }
    _listen(_cloud.watchProfile(uid), (v) {
      if (v == null || !v.isActive) {
        logout();
      } else {
        _currentUser = v;
      }
    });
    notifyListeners();
    return null;
  }

  void _listen<T>(Stream<T> stream, void Function(T) apply) {
    _subs.add(stream.listen(
      (value) {
        apply(value);
        notifyListeners();
      },
      onError: _onCloudError,
    ));
  }

  void _onCloudError(Object e) {
    _lastError = 'خطأ في قاعدة البيانات: $e';
    notifyListeners();
  }

  void _cancelSubs() {
    _sheetTimer?.cancel();
    for (final sub in _subs) {
      sub.cancel();
    }
    _subs.clear();
  }

  Future<void> logout() async {
    _cancelSubs();
    _currentUser = null;
    _records = [];
    _users = [];
    _sheetUrl = '';
    _knownPending = null;
    notifyListeners();
    await _cloud.signOut();
  }

  @override
  void dispose() {
    _cancelSubs();
    super.dispose();
  }

  // ===== الفلاتر =====
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setStatusFilter(String status) {
    _statusFilter = status;
    notifyListeners();
  }

  void setShiftFilter(String shift) {
    _shiftFilter = shift;
    notifyListeners();
  }

  List<ReceivingRecord> get filteredRecords {
    final q = _searchQuery.trim().toLowerCase();
    return _records.where((r) {
      if (_statusFilter != 'الكل' && r.itemStatus != _statusFilter) {
        return false;
      }
      if (_shiftFilter != 'الكل' && r.shift != _shiftFilter) {
        return false;
      }
      if (q.isEmpty) return true;
      return r.serialNumber.toString().contains(q) ||
          r.supplyOrderNumber.toLowerCase().contains(q) ||
          r.waybillNumber.toLowerCase().contains(q) ||
          r.itemCode.toLowerCase().contains(q) ||
          r.itemName.toLowerCase().contains(q) ||
          r.supplierName.toLowerCase().contains(q) ||
          r.vehicleNumber.toLowerCase().contains(q) ||
          r.driverName.toLowerCase().contains(q) ||
          r.scaleTicketNumber.toLowerCase().contains(q) ||
          r.inspectionReportNo.toLowerCase().contains(q);
    }).toList();
  }

  // ===== إحصائيات لوحة التحكم =====
  int get totalCount => _records.length;
  int get acceptedCount =>
      _records.where((r) => r.itemStatus == 'مقبول').length;
  int get rejectedCount =>
      _records.where((r) => r.itemStatus == 'مرفوض').length;
  int get pendingCount =>
      _records.where((r) => r.itemStatus == 'تحت الفحص').length;
  int get insideFactoryCount =>
      _records.where((r) => r.entryTime.isNotEmpty && r.exitTime.isEmpty).length;

  double get totalDifference => _records.fold<double>(
        0,
        (sum, r) => sum + (r.difference ?? 0),
      );

  int get nextSerialNumber {
    if (_records.isEmpty) return 1;
    final maxSerial =
        _records.map((r) => r.serialNumber).reduce((a, b) => a > b ? a : b);
    return maxSerial + 1;
  }

  // ===== عمليات السجلات =====
  // لا ننتظر رد الخادم: Firestore يحفظ محلياً فوراً ويرفع عند عودة الإنترنت
  Future<void> addOrUpdateRecord(
    ReceivingRecord record, {
    ReceivingRecord? base,
  }) async {
    final updated = record.copyWith(
      updatedAt: DateTime.now(),
      updatedBy: _currentUser?.name ?? '',
    );
    _cloud.saveRecord(updated, base).catchError(_onCloudError);
    _scheduleSheetSync();
  }

  Future<void> deleteRecord(String id) async {
    _cloud.deleteRecord(id).catchError(_onCloudError);
    _scheduleSheetSync();
  }

  /// يجمع التعديلات المتتالية في إرسال واحد
  void _scheduleSheetSync() {
    if (!isSheetLinked) return;
    _sheetTimer?.cancel();
    _sheetTimer = Timer(const Duration(seconds: 3), syncSheet);
  }

  // ===== إدارة الصلاحيات (للمدير فقط) =====
  Future<void> updateFieldPermission(
    UserRole role,
    RecordField field,
    FieldAccess access,
  ) async {
    if (role == UserRole.manager) return;
    _permissions = _permissions.withUpdatedAccess(role, field, access);
    notifyListeners();
    _cloud.savePermissions(_permissions).catchError(_onCloudError);
  }

  Future<void> resetPermissionsToDefault() async {
    _permissions = PermissionMatrix.defaults();
    notifyListeners();
    _cloud.savePermissions(_permissions).catchError(_onCloudError);
  }

  bool canEdit(RecordField field) => _permissions.canEdit(currentRole, field);
  bool canView(RecordField field) => _permissions.canView(currentRole, field);
  List<FieldMeta> get visibleFields => _permissions.visibleFields(currentRole);

  // ===== إدارة المستخدمين (للمدير فقط) =====
  /// يرجع رسالة خطأ، أو null عند النجاح
  Future<String?> saveUser(AppUser user) async {
    final exists = _users.any((u) => u.id == user.id);
    if (user.id == _currentUser?.id && user.role != UserRole.manager) {
      return 'لا يمكنك إزالة صلاحية المدير من حسابك';
    }
    if (!exists) {
      if (!RegExp(r'^[a-zA-Z0-9_-]+$').hasMatch(user.username)) {
        return 'اسم المستخدم حروف إنجليزية وأرقام فقط بدون مسافات';
      }
      if (user.password.length < 6) return 'كلمة المرور 6 أحرف على الأقل';
    }
    try {
      if (exists) {
        await _cloud.updateUser(user);
      } else {
        await _cloud.createUser(user, user.password);
      }
      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') return 'اسم المستخدم مستخدم من قبل';
      return 'تعذر إنشاء الحساب: ${e.message}';
    } catch (e) {
      return 'تعذر الحفظ: $e';
    }
  }

  Future<void> toggleUserActive(String userId) async {
    final user = _users.where((u) => u.id == userId).firstOrNull;
    if (user == null || user.id == _currentUser?.id) return; // لا توقف نفسك
    _cloud
        .updateUser(user.copyWith(isActive: !user.isActive))
        .catchError(_onCloudError);
  }

  // ===== Google Sheets =====
  Future<String?> saveSheetUrl(String url) async {
    final cleaned = url.trim();
    if (cleaned.isNotEmpty &&
        !(cleaned.startsWith('https://script.google.com/') &&
            cleaned.endsWith('/exec'))) {
      return 'اللينك لازم يبدأ بـ https://script.google.com وينتهي بـ /exec';
    }
    try {
      await _cloud.saveSheetUrl(cleaned);
    } catch (e) {
      return 'تعذر حفظ اللينك في Firebase: $e';
    }
    _sheetUrl = cleaned;
    notifyListeners();
    return null;
  }

  Future<bool> syncSheet() async {
    if (!isSheetLinked) return false;
    _isSyncing = true;
    _lastError = null;
    notifyListeners();
    try {
      await SheetService.push(
        url: _sheetUrl,
        idToken: await _cloud.idToken(),
        records: _records,
      );
      _lastSyncTime = DateTime.now();
      _lastSyncMessage = 'تم حفظ البيانات في Google Sheet';
      return true;
    } catch (e) {
      _lastError = 'فشل الحفظ في الشيت: $e';
      return false;
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  String generateCsv() => SheetService.buildCsvContent(_records);

  void clearMessages() {
    _lastError = null;
    _lastSyncMessage = null;
    notifyListeners();
  }
}
