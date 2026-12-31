/// تعريف الـ 30 عمود المطلوبين بالترتيب والمسميات الرسمية
enum RecordField {
  serialNumber,        // 1. م
  date,                // 2. التاريخ
  supplyOrderNumber,   // 3. رقم امر التوريد
  waybillNumber,       // 4. رقم البوليصة
  itemCode,            // 5. كود درايف
  jdCode,              // كود JD
  itemName,            // 6. الصنف
  unit,                // 7. الوحدة
  waybillWeight,       // 8. وزن البوليصة
  scaleTicketWeight,   // 9. وزن كارتة الميزان
  additionWeight,      // 10. اضافة
  difference,          // 11. الفرق (تلقائي)
  scaleTicketNumber,   // 12. رقم كارت الميزان
  vehicleType,         // 13. نوع السيارة
  itemStatus,          // 14. حالة الصنف (قائمة منسدلة)
  supplierCode,        // 15. كود المـــورد
  supplierName,        // 16. المورد
  transportCompany,    // 17. شركة النقل
  vehicleNumber,       // 18. رقم السيارة
  driverName,          // 19. اسم السائق
  driverPhone,         // 20. تليفون السائق
  weigherCode,         // 21. كود الوزان
  weigherName,         // 22. اسم الوزان
  inspectionReportNo,  // 23. رقم محضر الفحص
  arrivalTime,         // 24. ساعة وصول المصنع
  entryTime,           // 25. ساعة الدخول
  exitTime,            // 26. ساعة الخروج
  unloadingDuration,   // 27. مدة التفريغ (تلقائي)
  receiverName,        // 28. المستلم
  inspectorName,       // 29. القائم بالفحص
  shift,               // 30. الوردية
}

enum FieldSection {
  basic('البيانات الأساسية'),
  itemAndOrder('بيانات أمر التوريد والصنف'),
  weights('الأوزان والميزان'),
  gateAndVehicle('بيانات البوابة والسيارة والسائق'),
  inspectionAndTiming('الفحص والاستلام والتوقيتات');

  final String label;
  const FieldSection(this.label);
}

enum FieldInputType {
  autoSerial,
  autoComputed,
  date,
  time,
  number,
  text,
  phone,
  statusDropdown,
  shiftDropdown,
  unitDropdown,
  vehicleTypeDropdown,
}

class FieldMeta {
  final RecordField field;
  final int index;
  final String header;
  final FieldSection section;
  final FieldInputType inputType;
  final bool isComputed;
  final String defaultOwner; // 'security' | 'warehouse' | 'shared' | 'auto'

  const FieldMeta({
    required this.field,
    required this.index,
    required this.header,
    required this.section,
    required this.inputType,
    this.isComputed = false,
    required this.defaultOwner,
  });
}

class RecordFields {
  static const List<String> itemStatuses = [
    'مقبول',
    'مرفوض',
    'تحت الفحص',
  ];

  static const List<String> shifts = [
    'أولى',
    'تانية',
    'تالتة',
  ];

  static const List<String> units = [
    'طن',
    'كجم',
    'شكارة',
    'عدد',
    'لتر',
    'بالتة',
  ];

  static const List<String> vehicleTypes = [
    'دبابة',
    'جامبو',
    'وش',
    'جرار',
    'حاوية',
    'تومناية',
    'ملاكي',
    'تريلا',
  ];

  /// القائمة الكاملة لـ 30 عمود بنفس الترتيب والأسماء المطلوبة من المستخدم
  static const List<FieldMeta> all = [
    FieldMeta(
      field: RecordField.serialNumber,
      index: 1,
      header: 'م',
      section: FieldSection.basic,
      inputType: FieldInputType.autoSerial,
      isComputed: true,
      defaultOwner: 'auto',
    ),
    FieldMeta(
      field: RecordField.date,
      index: 2,
      header: 'التاريخ',
      section: FieldSection.basic,
      inputType: FieldInputType.date,
      defaultOwner: 'shared',
    ),
    FieldMeta(
      field: RecordField.supplyOrderNumber,
      index: 3,
      header: 'رقم امر التوريد',
      section: FieldSection.itemAndOrder,
      inputType: FieldInputType.text,
      defaultOwner: 'warehouse',
    ),
    FieldMeta(
      field: RecordField.waybillNumber,
      index: 4,
      header: 'رقم البوليصة',
      section: FieldSection.gateAndVehicle,
      inputType: FieldInputType.text,
      defaultOwner: 'security',
    ),
    FieldMeta(
      field: RecordField.itemCode,
      index: 5,
      header: 'كود درايف',
      section: FieldSection.itemAndOrder,
      inputType: FieldInputType.text,
      defaultOwner: 'warehouse',
    ),
    FieldMeta(
      field: RecordField.jdCode,
      index: 5,
      header: 'كود JD',
      section: FieldSection.itemAndOrder,
      inputType: FieldInputType.text,
      defaultOwner: 'warehouse',
    ),
    FieldMeta(
      field: RecordField.itemName,
      index: 6,
      header: 'الصنف',
      section: FieldSection.itemAndOrder,
      inputType: FieldInputType.text,
      defaultOwner: 'warehouse',
    ),
    FieldMeta(
      field: RecordField.unit,
      index: 7,
      header: 'الوحدة',
      section: FieldSection.itemAndOrder,
      inputType: FieldInputType.unitDropdown,
      defaultOwner: 'warehouse',
    ),
    FieldMeta(
      field: RecordField.waybillWeight,
      index: 8,
      header: 'وزن البوليصة',
      section: FieldSection.weights,
      inputType: FieldInputType.number,
      defaultOwner: 'warehouse',
    ),
    FieldMeta(
      field: RecordField.scaleTicketWeight,
      index: 9,
      header: 'وزن كارتة الميزان',
      section: FieldSection.weights,
      inputType: FieldInputType.number,
      defaultOwner: 'warehouse',
    ),
    FieldMeta(
      field: RecordField.additionWeight,
      index: 10,
      header: 'اضافة',
      section: FieldSection.weights,
      inputType: FieldInputType.number,
      defaultOwner: 'warehouse',
    ),
    FieldMeta(
      field: RecordField.difference,
      index: 11,
      header: 'الفرق',
      section: FieldSection.weights,
      inputType: FieldInputType.autoComputed,
      isComputed: true,
      defaultOwner: 'auto',
    ),
    FieldMeta(
      field: RecordField.scaleTicketNumber,
      index: 12,
      header: 'رقم كارت الميزان',
      section: FieldSection.weights,
      inputType: FieldInputType.text,
      defaultOwner: 'warehouse',
    ),
    FieldMeta(
      field: RecordField.vehicleType,
      index: 13,
      header: 'نوع السيارة',
      section: FieldSection.gateAndVehicle,
      inputType: FieldInputType.vehicleTypeDropdown,
      defaultOwner: 'security',
    ),
    FieldMeta(
      field: RecordField.itemStatus,
      index: 14,
      header: 'حالة الصنف',
      section: FieldSection.itemAndOrder,
      inputType: FieldInputType.statusDropdown,
      defaultOwner: 'warehouse',
    ),
    FieldMeta(
      field: RecordField.supplierCode,
      index: 15,
      header: 'كود المـــورد',
      section: FieldSection.itemAndOrder,
      inputType: FieldInputType.text,
      defaultOwner: 'warehouse',
    ),
    FieldMeta(
      field: RecordField.supplierName,
      index: 16,
      header: 'المورد',
      section: FieldSection.itemAndOrder,
      inputType: FieldInputType.text,
      defaultOwner: 'warehouse',
    ),
    FieldMeta(
      field: RecordField.transportCompany,
      index: 17,
      header: 'شركة النقل',
      section: FieldSection.gateAndVehicle,
      inputType: FieldInputType.text,
      defaultOwner: 'security',
    ),
    FieldMeta(
      field: RecordField.vehicleNumber,
      index: 18,
      header: 'رقم السيارة',
      section: FieldSection.gateAndVehicle,
      inputType: FieldInputType.text,
      defaultOwner: 'security',
    ),
    FieldMeta(
      field: RecordField.driverName,
      index: 19,
      header: 'اسم السائق',
      section: FieldSection.gateAndVehicle,
      inputType: FieldInputType.text,
      defaultOwner: 'security',
    ),
    FieldMeta(
      field: RecordField.driverPhone,
      index: 20,
      header: 'تليفون السائق',
      section: FieldSection.gateAndVehicle,
      inputType: FieldInputType.phone,
      defaultOwner: 'security',
    ),
    FieldMeta(
      field: RecordField.weigherCode,
      index: 21,
      header: 'كود الوزان',
      section: FieldSection.weights,
      inputType: FieldInputType.text,
      defaultOwner: 'warehouse',
    ),
    FieldMeta(
      field: RecordField.weigherName,
      index: 22,
      header: 'اسم الوزان',
      section: FieldSection.weights,
      inputType: FieldInputType.text,
      defaultOwner: 'warehouse',
    ),
    FieldMeta(
      field: RecordField.inspectionReportNo,
      index: 23,
      header: 'رقم محضر الفحص',
      section: FieldSection.inspectionAndTiming,
      inputType: FieldInputType.text,
      defaultOwner: 'warehouse',
    ),
    FieldMeta(
      field: RecordField.arrivalTime,
      index: 24,
      header: 'ساعة وصول المصنع',
      section: FieldSection.inspectionAndTiming,
      inputType: FieldInputType.time,
      defaultOwner: 'security',
    ),
    FieldMeta(
      field: RecordField.entryTime,
      index: 25,
      header: 'ساعة الدخول',
      section: FieldSection.inspectionAndTiming,
      inputType: FieldInputType.time,
      defaultOwner: 'security',
    ),
    FieldMeta(
      field: RecordField.exitTime,
      index: 26,
      header: 'ساعة الخروج',
      section: FieldSection.inspectionAndTiming,
      inputType: FieldInputType.time,
      defaultOwner: 'security',
    ),
    FieldMeta(
      field: RecordField.unloadingDuration,
      index: 27,
      header: 'مدة التفريغ',
      section: FieldSection.inspectionAndTiming,
      inputType: FieldInputType.autoComputed,
      isComputed: true,
      defaultOwner: 'auto',
    ),
    FieldMeta(
      field: RecordField.receiverName,
      index: 28,
      header: 'المستلم',
      section: FieldSection.inspectionAndTiming,
      inputType: FieldInputType.text,
      defaultOwner: 'warehouse',
    ),
    FieldMeta(
      field: RecordField.inspectorName,
      index: 29,
      header: 'القائم بالفحص',
      section: FieldSection.inspectionAndTiming,
      inputType: FieldInputType.text,
      defaultOwner: 'warehouse',
    ),
    FieldMeta(
      field: RecordField.shift,
      index: 30,
      header: 'الوردية',
      section: FieldSection.basic,
      inputType: FieldInputType.shiftDropdown,
      defaultOwner: 'shared',
    ),
  ];

  static FieldMeta metaOf(RecordField field) =>
      all.firstWhere((e) => e.field == field);

  static List<String> get headers => all.map((e) => e.header).toList();
}
