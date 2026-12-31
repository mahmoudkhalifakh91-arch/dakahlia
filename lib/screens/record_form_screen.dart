import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/record_fields.dart';
import '../core/theme/app_theme.dart';
import '../models/permission_model.dart';
import '../models/receiving_record.dart';
import '../models/user_model.dart';
import '../providers/app_state.dart';
import 'item_field.dart';

class RecordFormScreen extends StatefulWidget {
  final ReceivingRecord? existingRecord;

  const RecordFormScreen({super.key, this.existingRecord});

  @override
  State<RecordFormScreen> createState() => _RecordFormScreenState();
}

class _RecordFormScreenState extends State<RecordFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late DateTime _date;
  late String _itemStatus;
  late String _shift;
  late String _unit;

  final Map<RecordField, TextEditingController> _controllers = {};

  bool get _isEditing => widget.existingRecord != null;

  @override
  void initState() {
    super.initState();
    final r = widget.existingRecord;
    _date = r?.date ?? DateTime.now();
    _itemStatus = r?.itemStatus ?? 'تحت الفحص';
    _shift = r?.shift ?? 'أولى';
    _unit = r?.unit.isNotEmpty == true ? r!.unit : 'طن';

    _initCtrl(RecordField.supplyOrderNumber, r?.supplyOrderNumber ?? '');
    _initCtrl(RecordField.waybillNumber, r?.waybillNumber ?? '');
    _initCtrl(RecordField.itemCode, r?.itemCode ?? '');
    _initCtrl(RecordField.jdCode, r?.jdCode ?? '');
    _initCtrl(RecordField.vehicleType, r?.vehicleType ?? '');
    for (final name in (r?.naNumbers ?? '').split(',')) {
      for (final field in _numberFields) {
        if (field.name == name) _controllers[field]?.text = 'لا يوجد';
      }
    }
    context.read<AppState>().loadItems();
    _initCtrl(RecordField.itemName, r?.itemName ?? '');
    _initCtrl(RecordField.waybillWeight, r?.waybillWeight?.toString() ?? '');
    _initCtrl(RecordField.scaleTicketWeight, r?.scaleTicketWeight?.toString() ?? '');
    _initCtrl(RecordField.additionWeight, r?.additionWeight?.toString() ?? '');
    _initCtrl(RecordField.scaleTicketNumber, r?.scaleTicketNumber ?? '');
    _initCtrl(RecordField.supplierCode, r?.supplierCode ?? '');
    _initCtrl(RecordField.supplierName, r?.supplierName ?? '');
    _initCtrl(RecordField.transportCompany, r?.transportCompany ?? '');
    _initCtrl(RecordField.vehicleNumber, r?.vehicleNumber ?? '');
    _initCtrl(RecordField.driverName, r?.driverName ?? '');
    _initCtrl(RecordField.driverPhone, r?.driverPhone ?? '');
    _initCtrl(RecordField.weigherCode, r?.weigherCode ?? '');
    _initCtrl(RecordField.weigherName, r?.weigherName ?? '');
    _initCtrl(RecordField.inspectionReportNo, r?.inspectionReportNo ?? '');
    _initCtrl(RecordField.arrivalTime, r?.arrivalTime ?? '');
    _initCtrl(RecordField.entryTime, r?.entryTime ?? '');
    _initCtrl(RecordField.exitTime, r?.exitTime ?? '');
    _initCtrl(RecordField.receiverName, r?.receiverName ?? '');
    _initCtrl(RecordField.inspectorName, r?.inspectorName ?? '');
  }

  static const _numberFields = [
    RecordField.waybillWeight,
    RecordField.scaleTicketWeight,
    RecordField.additionWeight,
  ];

  static bool _isNa(String v) => v == '-' || v == 'لا يوجد';

  /// الشرطة تُحفظ «لا يوجد» حتى لا تُحسب خانة فارغة
  String _text(RecordField field) {
    final v = _controllers[field]!.text.trim();
    return _isNa(v) ? 'لا يوجد' : v;
  }

  Widget _naButton(TextEditingController ctrl) => IconButton(
        tooltip: 'لا يوجد',
        icon: const Icon(Icons.remove_rounded, size: 18),
        onPressed: () => ctrl.text = 'لا يوجد',
      );

  void _initCtrl(RecordField field, String value) {
    final c = TextEditingController(text: value);
    if (field == RecordField.waybillWeight ||
        field == RecordField.scaleTicketWeight ||
        field == RecordField.additionWeight ||
        field == RecordField.entryTime ||
        field == RecordField.exitTime) {
      c.addListener(() => setState(() {}));
    }
    _controllers[field] = c;
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  double? _parseDouble(RecordField field) {
    final raw = _controllers[field]?.text.trim() ?? '';
    if (raw.isEmpty) return null;
    return double.tryParse(raw.replaceAll(',', '.'));
  }

  ReceivingRecord _buildDraftRecord(AppState state) {
    final existing = widget.existingRecord;
    return ReceivingRecord(
      createdByRole:
          widget.existingRecord?.createdByRole ?? state.currentRole.name,
      id: existing?.id ?? 'rec_${DateTime.now().millisecondsSinceEpoch}',
      serialNumber: existing?.serialNumber ?? state.nextSerialNumber,
      date: _date,
      supplyOrderNumber: _text(RecordField.supplyOrderNumber),
      waybillNumber: _text(RecordField.waybillNumber),
      itemCode: _text(RecordField.itemCode),
      jdCode: _text(RecordField.jdCode),
      itemName: _text(RecordField.itemName),
      unit: _unit,
      waybillWeight: _parseDouble(RecordField.waybillWeight),
      scaleTicketWeight: _parseDouble(RecordField.scaleTicketWeight),
      additionWeight: _parseDouble(RecordField.additionWeight),
      scaleTicketNumber: _text(RecordField.scaleTicketNumber),
      vehicleType: _text(RecordField.vehicleType),
      naNumbers: _numberFields
          .where((f) => _isNa(_controllers[f]?.text.trim() ?? ''))
          .map((f) => f.name)
          .join(','),
      itemStatus: _itemStatus,
      supplierCode: _text(RecordField.supplierCode),
      supplierName: _text(RecordField.supplierName),
      transportCompany: _text(RecordField.transportCompany),
      vehicleNumber: _text(RecordField.vehicleNumber),
      driverName: _text(RecordField.driverName),
      driverPhone: _text(RecordField.driverPhone),
      weigherCode: _text(RecordField.weigherCode),
      weigherName: _text(RecordField.weigherName),
      inspectionReportNo: _text(RecordField.inspectionReportNo),
      arrivalTime: _text(RecordField.arrivalTime),
      entryTime: _text(RecordField.entryTime),
      exitTime: _text(RecordField.exitTime),
      receiverName: _text(RecordField.receiverName),
      inspectorName: _text(RecordField.inspectorName),
      shift: _shift,
      updatedAt: DateTime.now(),
      updatedBy: state.currentUser?.name ?? '',
    );
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final state = context.read<AppState>();
    final rec = _buildDraftRecord(state);
    await state.addOrUpdateRecord(rec, base: widget.existingRecord);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? 'تم تحديث السجل #${rec.serialNumber} بنجاح'
                : 'تم إضافة السجل #${rec.serialNumber} بنجاح',
          ),
        ),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final draft = _buildDraftRecord(state);
    final role = state.currentRole;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing
              ? 'تعديل السجل رقم #${widget.existingRecord!.serialNumber}'
              : 'إضافة حركة استلام جديدة (#${state.nextSerialNumber})',
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.accentYellow,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  role.label,
                  style: const TextStyle(
                    color: AppTheme.darkBlue,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      // أزرار الحفظ ثابتة أسفل الشاشة
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('إلغاء'),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save_rounded),
                label: Text(_isEditing ? 'حفظ التعديلات' : 'حفظ السجل'),
              ),
            ],
          ),
        ),
      ),
      body: Theme(
        data: _compact(Theme.of(context)),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth;
                final columns = w >= 1050
                    ? 6
                    : w >= 800
                        ? 4
                        : w >= 560
                            ? 3
                            : 2;
                final itemWidth = (w - (columns - 1) * 8) / columns;
                return Wrap(
                  spacing: 8,
                  runSpacing: 10,
                  children: [
                    for (final section in FieldSection.values)
                      for (final meta in RecordFields.all)
                        if (meta.section == section &&
                            state.canView(meta.field) &&
                            _stageReady(meta.field))
                          SizedBox(
                            width: itemWidth,
                            child: _buildFieldWidget(state, meta, draft),
                          ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  /// خانات وأزرار مصغرة حتى يظهر النموذج كله في شاشة واحدة
  ThemeData _compact(ThemeData theme) => theme.copyWith(
        visualDensity: VisualDensity.compact,
        inputDecorationTheme: theme.inputDecorationTheme.copyWith(
          isDense: true,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          prefixIconConstraints:
              const BoxConstraints(minWidth: 30, maxHeight: 30),
          suffixIconConstraints:
              const BoxConstraints(minWidth: 30, maxHeight: 30),
        ),
        iconButtonTheme: IconButtonThemeData(
          style: IconButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: const Size(28, 28),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ),
      );

  /// الأوقات بالترتيب: الوصول ثم الدخول ثم الخروج
  bool _stageReady(RecordField field) => switch (field) {
        RecordField.entryTime =>
          _controllers[RecordField.arrivalTime]!.text.isNotEmpty,
        RecordField.exitTime =>
          _controllers[RecordField.entryTime]!.text.isNotEmpty,
        _ => true,
      };

  Widget _stampButton(FieldMeta meta, TextEditingController ctrl) {
    String two(int n) => n.toString().padLeft(2, '0');
    return StreamBuilder<DateTime>(
      stream: Stream.periodic(
        const Duration(seconds: 1),
        (_) => DateTime.now(),
      ),
      builder: (context, snapshot) {
        final now = snapshot.data ?? DateTime.now();
        return FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: AppTheme.accentYellow,
            foregroundColor: AppTheme.darkBlue,
            minimumSize: const Size.fromHeight(40),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          icon: const Icon(Icons.touch_app_rounded, size: 18),
          label: FittedBox(
            child: Text(
              'تسجيل ${meta.header}  ${two(now.hour)}:${two(now.minute)}:${two(now.second)}',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          onPressed: () {
            final t = DateTime.now();
            setState(() => ctrl.text = '${two(t.hour)}:${two(t.minute)}');
          },
        );
      },
    );
  }

  Widget _buildFieldWidget(
    AppState state,
    FieldMeta meta,
    ReceivingRecord draft,
  ) {
    final access = state.permissions.accessFor(state.currentRole, meta.field);
    final enabled = access == FieldAccess.edit && !meta.isComputed;

    // الحقول المحسوبة تلقائياً
    if (meta.isComputed) {
      return InputDecorator(
        decoration: InputDecoration(
          labelText: '${meta.header} (تلقائي)',
          fillColor: AppTheme.primaryBlue.withValues(alpha: 0.05),
          prefixIcon: const Icon(Icons.auto_awesome, size: 18, color: AppTheme.primaryBlue),
        ),
        child: Text(
          draft.displayValue(meta.field),
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            color: AppTheme.primaryBlue,
          ),
        ),
      );
    }

    // التاريخ
    if (meta.inputType == FieldInputType.date) {
      return InkWell(
        onTap: enabled ? _pickDate : null,
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: enabled ? meta.header : '${meta.header} (عرض فقط)',
            prefixIcon: const Icon(Icons.calendar_today_rounded, size: 18),
            fillColor: enabled ? null : const Color(0xFFF0F3F6),
          ),
          child: Text(draft.formattedDate),
        ),
      );
    }

    // الوقت
    if (meta.inputType == FieldInputType.time) {
      final ctrl = _controllers[meta.field]!;
      if (ctrl.text.isEmpty && enabled) return _stampButton(meta, ctrl);
      // التصحيح للمدير، أو قبل حفظ الوقت لأول مرة
      final saved =
          widget.existingRecord?.displayValue(meta.field) == ctrl.text;
      final canUndo =
          enabled && (state.currentRole == UserRole.manager || !saved);
      return TextFormField(
        controller: ctrl,
        readOnly: true,
        decoration: InputDecoration(
          labelText: meta.header,
          prefixIcon: const Icon(Icons.access_time_rounded, size: 18),
          suffixIcon: canUndo && ctrl.text.isNotEmpty
              ? IconButton(
                  tooltip: 'تراجع',
                  icon: const Icon(Icons.undo_rounded, size: 16),
                  onPressed: () => setState(ctrl.clear),
                )
              : null,
          fillColor: const Color(0xFFF0F3F6),
        ),
      );
    }

    // قائمة حالة الصنف المنسدلة (مقبول - مرفوض - تحت الفحص)
    if (meta.inputType == FieldInputType.statusDropdown) {
      return DropdownButtonFormField<String>(
        initialValue: _itemStatus,
        decoration: InputDecoration(
          labelText: enabled ? meta.header : '${meta.header} (عرض فقط)',
          prefixIcon: const Icon(Icons.verified_outlined, size: 18),
          fillColor: enabled ? null : const Color(0xFFF0F3F6),
        ),
        items: RecordFields.itemStatuses.map((s) {
          final color = s == 'مقبول'
              ? AppTheme.acceptedGreen
              : s == 'مرفوض'
                  ? AppTheme.rejectedRed
                  : AppTheme.pendingAmber;
          return DropdownMenuItem(
            value: s,
            child: Text(s, style: TextStyle(color: color, fontWeight: FontWeight.w700)),
          );
        }).toList(),
        onChanged: enabled
            ? (v) {
                if (v != null) setState(() => _itemStatus = v);
              }
            : null,
      );
    }

    // الوردية
    if (meta.inputType == FieldInputType.shiftDropdown) {
      return DropdownButtonFormField<String>(
        initialValue: _shift,
        decoration: InputDecoration(
          labelText: enabled ? meta.header : '${meta.header} (عرض فقط)',
          prefixIcon: const Icon(Icons.schedule_rounded, size: 18),
          fillColor: enabled ? null : const Color(0xFFF0F3F6),
        ),
        items: RecordFields.shifts
            .map((s) => DropdownMenuItem(value: s, child: Text(s)))
            .toList(),
        onChanged: enabled
            ? (v) {
                if (v != null) setState(() => _shift = v);
              }
            : null,
      );
    }

    // الوحدة
    if (meta.inputType == FieldInputType.unitDropdown) {
      return DropdownButtonFormField<String>(
        initialValue: RecordFields.units.contains(_unit) ? _unit : RecordFields.units.first,
        decoration: InputDecoration(
          labelText: enabled ? meta.header : '${meta.header} (عرض فقط)',
          fillColor: enabled ? null : const Color(0xFFF0F3F6),
        ),
        items: RecordFields.units
            .map((u) => DropdownMenuItem(value: u, child: Text(u)))
            .toList(),
        onChanged: enabled
            ? (v) {
                if (v != null) setState(() => _unit = v);
              }
            : null,
      );
    }

    // نوع السيارة
    if (meta.inputType == FieldInputType.vehicleTypeDropdown) {
      final ctrl = _controllers[meta.field]!;
      // الأنواع الجديدة تظهر للجميع بعد حفظها في أي تسجيلة
      final types = {
        ...RecordFields.vehicleTypes,
        ...state.vehicleTypes,
        'لا يوجد',
      };
      return TextFormField(
        controller: ctrl,
        enabled: enabled,
        decoration: InputDecoration(
          labelText: enabled ? meta.header : '${meta.header} (عرض فقط)',
          hintText: 'اختر أو اكتب نوع جديد',
          fillColor: enabled ? null : const Color(0xFFF0F3F6),
          suffixIcon: PopupMenuButton<String>(
            enabled: enabled,
            icon: const Icon(Icons.arrow_drop_down_rounded),
            onSelected: (v) => ctrl.text = v,
            itemBuilder: (_) => [
              for (final t in types) PopupMenuItem(value: t, child: Text(t)),
            ],
          ),
        ),
      );
    }

    // نص / رقم / هاتف
    final ctrl = _controllers[meta.field]!;
    final isNumber = meta.inputType == FieldInputType.number;
    final isPhone = meta.inputType == FieldInputType.phone;

    const itemFields = [
      RecordField.itemCode,
      RecordField.jdCode,
      RecordField.itemName,
    ];
    if (itemFields.contains(meta.field)) {
      return ItemField(
        column: itemFields.indexOf(meta.field),
        controllers: [for (final f in itemFields) _controllers[f]!],
        items: state.items,
        enabled: enabled,
        label: enabled ? meta.header : '${meta.header} (عرض فقط)',
        validator: (value) => state.currentRole == UserRole.security &&
                meta.field == RecordField.itemName &&
                (value ?? '').trim().isEmpty
            ? 'مطلوب'
            : null,
      );
    }

    return TextFormField(
      controller: ctrl,
      enabled: enabled,
      validator: (value) => state.currentRole == UserRole.security &&
              meta.field == RecordField.vehicleNumber &&
              (value ?? '').trim().isEmpty
          ? 'مطلوب'
          : null,
      keyboardType: isNumber
          ? const TextInputType.numberWithOptions(decimal: true)
          : isPhone
              ? TextInputType.phone
              : TextInputType.text,
      decoration: InputDecoration(
        labelText: enabled ? meta.header : '${meta.header} (عرض فقط)',
        fillColor: enabled ? null : const Color(0xFFF0F3F6),
        suffixIcon: enabled ? _naButton(ctrl) : null,
        prefixIcon: isPhone
            ? const Icon(Icons.phone_outlined, size: 18)
            : isNumber
                ? const Icon(Icons.scale_outlined, size: 18)
                : null,
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() => _date = picked);
    }
  }


}
