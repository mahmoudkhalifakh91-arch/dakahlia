import '../core/constants/record_fields.dart';

class ReceivingRecord {
  final String id;
  final int serialNumber; // 1. م
  final DateTime date; // 2. التاريخ
  final String supplyOrderNumber; // 3. رقم امر التوريد
  final String waybillNumber; // 4. رقم البوليصة
  final String itemCode; // 5. كود درايف
  final String jdCode;
  final String itemName; // 6. الصنف
  final String unit; // 7. الوحدة
  final double? waybillWeight; // 8. وزن البوليصة
  final double? scaleTicketWeight; // 9. وزن كارتة الميزان
  final double? additionWeight; // 10. اضافة
  // 11. الفرق -> محسوب تلقائياً
  final String scaleTicketNumber; // 12. رقم كارت الميزان
  final String vehicleType; // 13. نوع السيارة
  /// أسماء الأعمدة الرقمية المعلّمة «لا يوجد» مفصولة بفاصلة
  final String naNumbers;
  /// دور من بدأ التسجيلة: security أو warehouse
  final String createdByRole;
  final String itemStatus; // 14. حالة الصنف (مقبول - مرفوض - تحت الفحص)
  final String supplierCode; // 15. كود المـــورد
  final String supplierName; // 16. المورد
  final String transportCompany; // 17. شركة النقل
  final String vehicleNumber; // 18. رقم السيارة
  final String driverName; // 19. اسم السائق
  final String driverPhone; // 20. تليفون السائق
  final String weigherCode; // 21. كود الوزان
  final String weigherName; // 22. اسم الوزان
  final String inspectionReportNo; // 23. رقم محضر الفحص
  final String arrivalTime; // 24. ساعة وصول المصنع (HH:mm)
  final String entryTime; // 25. ساعة الدخول (HH:mm)
  final String exitTime; // 26. ساعة الخروج (HH:mm)
  // 27. مدة التفريغ -> محسوب تلقائياً
  final String receiverName; // 28. المستلم
  final String inspectorName; // 29. القائم بالفحص
  final String shift; // 30. الوردية

  final DateTime updatedAt;
  final String updatedBy;

  const ReceivingRecord({
    required this.id,
    required this.serialNumber,
    required this.date,
    this.supplyOrderNumber = '',
    this.waybillNumber = '',
    this.itemCode = '',
    this.jdCode = '',
    this.itemName = '',
    this.unit = 'طن',
    this.waybillWeight,
    this.scaleTicketWeight,
    this.additionWeight,
    this.scaleTicketNumber = '',
    this.vehicleType = '',
    this.naNumbers = '',
    this.createdByRole = '',
    this.itemStatus = 'تحت الفحص',
    this.supplierCode = '',
    this.supplierName = '',
    this.transportCompany = '',
    this.vehicleNumber = '',
    this.driverName = '',
    this.driverPhone = '',
    this.weigherCode = '',
    this.weigherName = '',
    this.inspectionReportNo = '',
    this.arrivalTime = '',
    this.entryTime = '',
    this.exitTime = '',
    this.receiverName = '',
    this.inspectorName = '',
    this.shift = 'أولى',
    required this.updatedAt,
    this.updatedBy = '',
  });

  /// الفرق = وزن البوليصة - وزن كارتة الميزان
  double? get difference {
    if (waybillWeight == null || scaleTicketWeight == null) return null;
    return double.parse(
      (waybillWeight! - scaleTicketWeight!).toStringAsFixed(3),
    );
  }

  /// الأعمدة المطلوبة من المخازن لاعتبار التسجيلة مكتملة
  static const List<RecordField> warehouseRequired = [
    RecordField.itemCode,
    RecordField.itemName,
    RecordField.supplierName,
    RecordField.waybillWeight,
    RecordField.scaleTicketWeight,
    RecordField.scaleTicketNumber,
    RecordField.receiverName,
  ];

  static const List<RecordField> securityRequired = [
    RecordField.itemName,
    RecordField.vehicleNumber,
    RecordField.vehicleType,
    RecordField.driverName,
  ];

  bool _missing(RecordField f) {
    final v = displayValue(f).trim();
    return v.isEmpty || v == '-';
  }

  bool get isPendingWarehouse => warehouseRequired.any(_missing);

  /// تسجيلة بدأتها المخازن وتنتظر بيانات البوابة
  bool get isPendingSecurity =>
      createdByRole == 'warehouse' && securityRequired.any(_missing);

  /// تحويل أسماء الورديات القديمة
  static String normalizeShift(String? value) => switch (value) {
        'مسائية' || 'تانية' => 'تانية',
        'ليلية' || 'تالتة' => 'تالتة',
        _ => 'أولى',
      };

  /// حساب مدة التفريغ بالدقائق بين ساعة الدخول وساعة الخروج (يدعم الوردية الليلية)
  int? get unloadingMinutes {
    final entry = _parseTimeMinutes(entryTime);
    final exit = _parseTimeMinutes(exitTime);
    if (entry == null || exit == null) return null;
    var diff = exit - entry;
    if (diff < 0) {
      diff += 24 * 60; // عبور منتصف الليل
    }
    return diff;
  }

  /// نص مدة التفريغ بصيغة واضحة (HH:mm و وصف عربي مختصر)
  String get unloadingDurationText {
    final mins = unloadingMinutes;
    if (mins == null) return '-';
    final h = mins ~/ 60;
    final m = mins % 60;
    if (h == 0) return '$m د';
    if (m == 0) return '$h س';
    return '$h س $m د';
  }

  String get unloadingDurationHHMM {
    final mins = unloadingMinutes;
    if (mins == null) return '';
    final h = (mins ~/ 60).toString().padLeft(2, '0');
    final m = (mins % 60).toString().padLeft(2, '0');
    return '$h:$m';
  }

  static int? _parseTimeMinutes(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final parts = trimmed.split(':');
    if (parts.length < 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null || h < 0 || h > 23 || m < 0 || m > 59) {
      return null;
    }
    return h * 60 + m;
  }

  String get formattedDate {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// إرجاع القيمة المعروضة لأي عمود من الـ 30 عمود
  String displayValue(RecordField field) {
    if (naNumbers.split(',').contains(field.name)) return 'لا يوجد';
    switch (field) {
      case RecordField.serialNumber:
        return serialNumber.toString();
      case RecordField.date:
        return formattedDate;
      case RecordField.supplyOrderNumber:
        return supplyOrderNumber;
      case RecordField.waybillNumber:
        return waybillNumber;
      case RecordField.itemCode:
        return itemCode;
      case RecordField.jdCode:
        return jdCode;
      case RecordField.itemName:
        return itemName;
      case RecordField.unit:
        return unit;
      case RecordField.waybillWeight:
        return _fmtNum(waybillWeight);
      case RecordField.scaleTicketWeight:
        return _fmtNum(scaleTicketWeight);
      case RecordField.additionWeight:
        return _fmtNum(additionWeight);
      case RecordField.difference:
        return _fmtNum(difference);
      case RecordField.scaleTicketNumber:
        return scaleTicketNumber;
      case RecordField.vehicleType:
        return vehicleType;
      case RecordField.itemStatus:
        return itemStatus;
      case RecordField.supplierCode:
        return supplierCode;
      case RecordField.supplierName:
        return supplierName;
      case RecordField.transportCompany:
        return transportCompany;
      case RecordField.vehicleNumber:
        return vehicleNumber;
      case RecordField.driverName:
        return driverName;
      case RecordField.driverPhone:
        return driverPhone;
      case RecordField.weigherCode:
        return weigherCode;
      case RecordField.weigherName:
        return weigherName;
      case RecordField.inspectionReportNo:
        return inspectionReportNo;
      case RecordField.arrivalTime:
        return arrivalTime;
      case RecordField.entryTime:
        return entryTime;
      case RecordField.exitTime:
        return exitTime;
      case RecordField.unloadingDuration:
        return unloadingDurationText;
      case RecordField.receiverName:
        return receiverName;
      case RecordField.inspectorName:
        return inspectorName;
      case RecordField.shift:
        return shift;
    }
  }

  static String _fmtNum(double? val) {
    if (val == null) return '-';
    if (val == val.roundToDouble()) return val.toStringAsFixed(0);
    return val.toStringAsFixed(3).replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  }

  List<String> toCsvRow() => RecordFields.all.map((m) {
        if (m.field == RecordField.unloadingDuration) {
          return unloadingDurationHHMM;
        }
        final v = displayValue(m.field);
        return v == '-' ? '' : v;
      }).toList();

  ReceivingRecord copyWith({
    String? id,
    int? serialNumber,
    DateTime? date,
    String? supplyOrderNumber,
    String? waybillNumber,
    String? itemCode,
    String? jdCode,
    String? itemName,
    String? unit,
    double? waybillWeight,
    bool clearWaybillWeight = false,
    double? scaleTicketWeight,
    bool clearScaleTicketWeight = false,
    double? additionWeight,
    bool clearAdditionWeight = false,
    String? scaleTicketNumber,
    String? vehicleType,
    String? naNumbers,
    String? itemStatus,
    String? supplierCode,
    String? supplierName,
    String? transportCompany,
    String? vehicleNumber,
    String? driverName,
    String? driverPhone,
    String? weigherCode,
    String? weigherName,
    String? inspectionReportNo,
    String? arrivalTime,
    String? entryTime,
    String? exitTime,
    String? receiverName,
    String? inspectorName,
    String? shift,
    DateTime? updatedAt,
    String? updatedBy,
  }) {
    return ReceivingRecord(
      id: id ?? this.id,
      serialNumber: serialNumber ?? this.serialNumber,
      date: date ?? this.date,
      supplyOrderNumber: supplyOrderNumber ?? this.supplyOrderNumber,
      waybillNumber: waybillNumber ?? this.waybillNumber,
      itemCode: itemCode ?? this.itemCode,
      jdCode: jdCode ?? this.jdCode,
      itemName: itemName ?? this.itemName,
      unit: unit ?? this.unit,
      waybillWeight:
          clearWaybillWeight ? null : (waybillWeight ?? this.waybillWeight),
      scaleTicketWeight: clearScaleTicketWeight
          ? null
          : (scaleTicketWeight ?? this.scaleTicketWeight),
      additionWeight:
          clearAdditionWeight ? null : (additionWeight ?? this.additionWeight),
      scaleTicketNumber: scaleTicketNumber ?? this.scaleTicketNumber,
      vehicleType: vehicleType ?? this.vehicleType,
      naNumbers: naNumbers ?? this.naNumbers,
      createdByRole: createdByRole,
      itemStatus: itemStatus ?? this.itemStatus,
      supplierCode: supplierCode ?? this.supplierCode,
      supplierName: supplierName ?? this.supplierName,
      transportCompany: transportCompany ?? this.transportCompany,
      vehicleNumber: vehicleNumber ?? this.vehicleNumber,
      driverName: driverName ?? this.driverName,
      driverPhone: driverPhone ?? this.driverPhone,
      weigherCode: weigherCode ?? this.weigherCode,
      weigherName: weigherName ?? this.weigherName,
      inspectionReportNo: inspectionReportNo ?? this.inspectionReportNo,
      arrivalTime: arrivalTime ?? this.arrivalTime,
      entryTime: entryTime ?? this.entryTime,
      exitTime: exitTime ?? this.exitTime,
      receiverName: receiverName ?? this.receiverName,
      inspectorName: inspectorName ?? this.inspectorName,
      shift: shift ?? this.shift,
      updatedAt: updatedAt ?? this.updatedAt,
      updatedBy: updatedBy ?? this.updatedBy,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'serialNumber': serialNumber,
        'date': date.toIso8601String(),
        'supplyOrderNumber': supplyOrderNumber,
        'waybillNumber': waybillNumber,
        'itemCode': itemCode,
        'jdCode': jdCode,
        'itemName': itemName,
        'unit': unit,
        'waybillWeight': waybillWeight,
        'scaleTicketWeight': scaleTicketWeight,
        'additionWeight': additionWeight,
        'difference': difference,
        'scaleTicketNumber': scaleTicketNumber,
        'vehicleType': vehicleType,
        'naNumbers': naNumbers,
        'createdByRole': createdByRole,
        'itemStatus': itemStatus,
        'supplierCode': supplierCode,
        'supplierName': supplierName,
        'transportCompany': transportCompany,
        'vehicleNumber': vehicleNumber,
        'driverName': driverName,
        'driverPhone': driverPhone,
        'weigherCode': weigherCode,
        'weigherName': weigherName,
        'inspectionReportNo': inspectionReportNo,
        'arrivalTime': arrivalTime,
        'entryTime': entryTime,
        'exitTime': exitTime,
        'unloadingDuration': unloadingDurationHHMM,
        'receiverName': receiverName,
        'inspectorName': inspectorName,
        'shift': shift,
        'updatedAt': updatedAt.toIso8601String(),
        'updatedBy': updatedBy,
      };

  factory ReceivingRecord.fromJson(Map<String, dynamic> json) =>
      ReceivingRecord(
        id: json['id'] as String? ?? '',
        serialNumber: (json['serialNumber'] as num?)?.toInt() ?? 0,
        date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
        supplyOrderNumber: json['supplyOrderNumber'] as String? ?? '',
        waybillNumber: json['waybillNumber'] as String? ?? '',
        itemCode: json['itemCode'] as String? ?? '',
        jdCode: json['jdCode'] as String? ?? '',
        itemName: json['itemName'] as String? ?? '',
        unit: json['unit'] as String? ?? 'طن',
        waybillWeight: (json['waybillWeight'] as num?)?.toDouble(),
        scaleTicketWeight: (json['scaleTicketWeight'] as num?)?.toDouble(),
        additionWeight: (json['additionWeight'] as num?)?.toDouble(),
        scaleTicketNumber: json['scaleTicketNumber'] as String? ?? '',
        vehicleType: json['vehicleType'] as String? ?? '',
        naNumbers: json['naNumbers'] as String? ?? '',
        createdByRole: json['createdByRole'] as String? ?? '',
        itemStatus: json['itemStatus'] as String? ?? 'تحت الفحص',
        supplierCode: json['supplierCode'] as String? ?? '',
        supplierName: json['supplierName'] as String? ?? '',
        transportCompany: json['transportCompany'] as String? ?? '',
        vehicleNumber: json['vehicleNumber'] as String? ?? '',
        driverName: json['driverName'] as String? ?? '',
        driverPhone: json['driverPhone'] as String? ?? '',
        weigherCode: json['weigherCode'] as String? ?? '',
        weigherName: json['weigherName'] as String? ?? '',
        inspectionReportNo: json['inspectionReportNo'] as String? ?? '',
        arrivalTime: json['arrivalTime'] as String? ?? '',
        entryTime: json['entryTime'] as String? ?? '',
        exitTime: json['exitTime'] as String? ?? '',
        receiverName: json['receiverName'] as String? ?? '',
        inspectorName: json['inspectorName'] as String? ?? '',
        shift: normalizeShift(json['shift'] as String?),
        updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
            DateTime.now(),
        updatedBy: json['updatedBy'] as String? ?? '',
      );

  static List<ReceivingRecord> sampleData() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    return [
      ReceivingRecord(
        id: 'rec_1',
        serialNumber: 1,
        date: today,
        supplyOrderNumber: 'PO-2026-1041',
        waybillNumber: 'WB-88912',
        itemCode: 'RM-101',
        itemName: 'ذرة صفراء مستوردة',
        unit: 'طن',
        waybillWeight: 32.500,
        scaleTicketWeight: 32.420,
        additionWeight: 32.400,
        scaleTicketNumber: 'SC-7741',
        vehicleType: 'تريلا',
        itemStatus: 'مقبول',
        supplierCode: 'SUP-014',
        supplierName: 'شركة النيل للحبوب والأعلاف',
        transportCompany: 'الدلتا للنقل السريع',
        vehicleNumber: 'د ق هـ 4512',
        driverName: 'محمود حسن إبراهيم',
        driverPhone: '01012345678',
        weigherCode: 'W-05',
        weigherName: 'خالد عبد الرحمن',
        inspectionReportNo: 'INS-9910',
        arrivalTime: '08:15',
        entryTime: '08:40',
        exitTime: '10:25',
        receiverName: 'إبراهيم علي',
        inspectorName: 'د. سارة أحمد',
        shift: 'أولى',
        updatedAt: now,
        updatedBy: 'إبراهيم علي',
      ),
      ReceivingRecord(
        id: 'rec_2',
        serialNumber: 2,
        date: today,
        supplyOrderNumber: 'PO-2026-1042',
        waybillNumber: 'WB-88919',
        itemCode: 'RM-204',
        itemName: 'كسب فول صويا 46%',
        unit: 'طن',
        waybillWeight: 28.000,
        scaleTicketWeight: 27.950,
        additionWeight: 27.950,
        scaleTicketNumber: 'SC-7745',
        vehicleType: 'تريلا',
        itemStatus: 'مقبول',
        supplierCode: 'SUP-021',
        supplierName: 'المتحدة للزيوت والبروتين',
        transportCompany: 'الشرق الأوسط للنقل',
        vehicleNumber: 'ق ل ي 8834',
        driverName: 'سعيد فتحي محمد',
        driverPhone: '01122334455',
        weigherCode: 'W-05',
        weigherName: 'خالد عبد الرحمن',
        inspectionReportNo: 'INS-9912',
        arrivalTime: '09:30',
        entryTime: '10:00',
        exitTime: '11:30',
        receiverName: 'إبراهيم علي',
        inspectorName: 'د. سارة أحمد',
        shift: 'أولى',
        updatedAt: now,
        updatedBy: 'إبراهيم علي',
      ),
      ReceivingRecord(
        id: 'rec_3',
        serialNumber: 3,
        date: today,
        supplyOrderNumber: 'PO-2026-1045',
        waybillNumber: 'WB-88925',
        itemCode: 'PM-310',
        itemName: 'بريمكس فيتامينات ومعادن',
        unit: 'كجم',
        waybillWeight: 2500,
        scaleTicketWeight: 2480,
        additionWeight: 2460,
        scaleTicketNumber: 'SC-7752',
        vehicleType: 'جامبو',
        itemStatus: 'تحت الفحص',
        supplierCode: 'SUP-008',
        supplierName: 'الإسكندرية للإضافات البيطرية',
        transportCompany: 'نقل خاص',
        vehicleNumber: 'س ك ن 3091',
        driverName: 'علي جمال الدين',
        driverPhone: '01233445566',
        weigherCode: 'W-02',
        weigherName: 'طارق مصطفى',
        inspectionReportNo: 'INS-9918',
        arrivalTime: '12:10',
        entryTime: '12:35',
        exitTime: '',
        receiverName: 'هاني سعيد',
        inspectorName: 'د. عمر نبيل',
        shift: 'تانية',
        updatedAt: now,
        updatedBy: 'محمد السيد',
      ),
      ReceivingRecord(
        id: 'rec_4',
        serialNumber: 4,
        date: yesterday,
        supplyOrderNumber: 'PO-2026-1038',
        waybillNumber: 'WB-88890',
        itemCode: 'RM-109',
        itemName: 'ردة خشنة محلية',
        unit: 'طن',
        waybillWeight: 18.000,
        scaleTicketWeight: 17.850,
        additionWeight: 17.400,
        scaleTicketNumber: 'SC-7728',
        vehicleType: 'نقل ثقيل',
        itemStatus: 'مرفوض',
        supplierCode: 'SUP-033',
        supplierName: 'مطاحن الدلتا الحديثة',
        transportCompany: 'المنصورة للنقل',
        vehicleNumber: 'د ب ط 9102',
        driverName: 'رمضان عبد الله',
        driverPhone: '01544556677',
        weigherCode: 'W-01',
        weigherName: 'مصطفى كمال',
        inspectionReportNo: 'INS-9901',
        arrivalTime: '23:10',
        entryTime: '23:30',
        exitTime: '01:15',
        receiverName: 'إبراهيم علي',
        inspectorName: 'د. عمر نبيل',
        shift: 'تالتة',
        updatedAt: yesterday,
        updatedBy: 'د. عمر نبيل',
      ),
    ];
  }
}
