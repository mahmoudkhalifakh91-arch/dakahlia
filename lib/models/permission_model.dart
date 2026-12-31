import '../core/constants/record_fields.dart';
import 'user_model.dart';

/// مستوى صلاحية المستخدم على كل عمود
enum FieldAccess {
  edit('edit', 'تعديل'),
  view('view', 'عرض فقط'),
  hidden('hidden', 'مخفي');

  final String key;
  final String label;
  const FieldAccess(this.key, this.label);

  static FieldAccess fromKey(String key) {
    return FieldAccess.values.firstWhere(
      (e) => e.key == key,
      orElse: () => FieldAccess.view,
    );
  }
}

/// مصفوفة الصلاحيات الديناميكية التي يتحكم بها المدير لكل دور (أمن البوابة / المخازن)
class PermissionMatrix {
  final Map<UserRole, Map<RecordField, FieldAccess>> _rules;

  PermissionMatrix(this._rules);

  /// المدير يمتلك دائماً صلاحية التعديل والعرض لجميع الحقول (عدا الحقول المحسوبة تلقائياً)
  FieldAccess accessFor(UserRole role, RecordField field) {
    final meta = RecordFields.metaOf(field);
    if (role == UserRole.manager) {
      return meta.isComputed ? FieldAccess.view : FieldAccess.edit;
    }
    // الأمن لازم يسجل اسم الخامة عشان يظهر في إشعار المخازن
    if (role == UserRole.security &&
        (field == RecordField.itemName ||
            field == RecordField.itemCode ||
            field == RecordField.jdCode)) {
      return FieldAccess.edit;
    }
    // كود JD يأخذ نفس صلاحية كود درايف
    if (field == RecordField.jdCode) field = RecordField.itemCode;
    final access = _rules[role]?[field] ?? FieldAccess.view;
    if (meta.isComputed && access == FieldAccess.edit) {
      return FieldAccess.view;
    }
    return access;
  }

  bool canEdit(UserRole role, RecordField field) =>
      accessFor(role, field) == FieldAccess.edit;

  bool canView(UserRole role, RecordField field) =>
      accessFor(role, field) != FieldAccess.hidden;

  List<FieldMeta> visibleFields(UserRole role) =>
      RecordFields.all.where((m) => canView(role, m.field)).toList();

  PermissionMatrix withUpdatedAccess(
    UserRole role,
    RecordField field,
    FieldAccess access,
  ) {
    final copy = <UserRole, Map<RecordField, FieldAccess>>{
      for (final entry in _rules.entries)
        entry.key: Map<RecordField, FieldAccess>.from(entry.value),
    };
    copy.putIfAbsent(role, () => {});
    copy[role]![field] = access;
    return PermissionMatrix(copy);
  }

  /// الإعداد الافتراضي الذكي للصلاحيات
  factory PermissionMatrix.defaults() {
    final securityMap = <RecordField, FieldAccess>{};
    final warehouseMap = <RecordField, FieldAccess>{};

    for (final meta in RecordFields.all) {
      switch (meta.defaultOwner) {
        case 'security':
          securityMap[meta.field] = FieldAccess.edit;
          warehouseMap[meta.field] = FieldAccess.view;
          break;
        case 'warehouse':
          securityMap[meta.field] = FieldAccess.view;
          warehouseMap[meta.field] = FieldAccess.edit;
          break;
        case 'shared':
          securityMap[meta.field] = FieldAccess.edit;
          warehouseMap[meta.field] = FieldAccess.edit;
          break;
        case 'auto':
        default:
          securityMap[meta.field] = FieldAccess.view;
          warehouseMap[meta.field] = FieldAccess.view;
          break;
      }
    }

    // إخفاء بعض الحقول المالية/الأوزان الحساسة عن الأمن افتراضياً (ويمكن للمدير إظهارها)
    securityMap[RecordField.supplyOrderNumber] = FieldAccess.view;
    securityMap[RecordField.waybillWeight] = FieldAccess.view;
    securityMap[RecordField.scaleTicketWeight] = FieldAccess.view;
    securityMap[RecordField.additionWeight] = FieldAccess.hidden;
    securityMap[RecordField.difference] = FieldAccess.hidden;
    securityMap[RecordField.inspectionReportNo] = FieldAccess.hidden;
    securityMap[RecordField.weigherCode] = FieldAccess.hidden;
    securityMap[RecordField.weigherName] = FieldAccess.hidden;

    return PermissionMatrix({
      UserRole.security: securityMap,
      UserRole.warehouse: warehouseMap,
    });
  }

  Map<String, dynamic> toJson() => {
        for (final roleEntry in _rules.entries)
          roleEntry.key.key: {
            for (final fieldEntry in roleEntry.value.entries)
              fieldEntry.key.name: fieldEntry.value.key,
          },
      };

  factory PermissionMatrix.fromJson(Map<String, dynamic> json) {
    final defaults = PermissionMatrix.defaults();
    final result = <UserRole, Map<RecordField, FieldAccess>>{
      UserRole.security: Map<RecordField, FieldAccess>.from(
        defaults._rules[UserRole.security]!,
      ),
      UserRole.warehouse: Map<RecordField, FieldAccess>.from(
        defaults._rules[UserRole.warehouse]!,
      ),
    };

    for (final role in [UserRole.security, UserRole.warehouse]) {
      final rawRoleMap = json[role.key];
      if (rawRoleMap is Map<String, dynamic>) {
        for (final field in RecordField.values) {
          final rawVal = rawRoleMap[field.name];
          if (rawVal is String) {
            result[role]![field] = FieldAccess.fromKey(rawVal);
          }
        }
      }
    }
    return PermissionMatrix(result);
  }
}
