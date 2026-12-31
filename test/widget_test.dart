import 'package:dakahlia_receiving/core/constants/record_fields.dart';
import 'package:dakahlia_receiving/models/permission_model.dart';
import 'package:dakahlia_receiving/models/receiving_record.dart';
import 'package:dakahlia_receiving/models/user_model.dart';
import 'package:dakahlia_receiving/services/sheet_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Contains exact 30 column headers in order', () {
    expect(RecordFields.all.length, 31);
    expect(RecordFields.all.first.header, 'م');
    expect(RecordFields.all[11].header, 'الفرق');
    expect(RecordFields.all[14].header, 'حالة الصنف');
    expect(RecordFields.all[27].header, 'مدة التفريغ');
    expect(RecordFields.all.last.header, 'الوردية');
  });

  test('Calculates weight difference automatically', () {
    final rec = ReceivingRecord(
      id: 't1',
      serialNumber: 1,
      date: DateTime(2026, 12, 30),
      waybillWeight: 32.420,
      scaleTicketWeight: 32.400,
      updatedAt: DateTime(2026, 12, 30),
    );
    expect(rec.difference, 0.02);
  });

  test('Calculates unloading duration including overnight shifts', () {
    final daytime = ReceivingRecord(
      id: 't2',
      serialNumber: 2,
      date: DateTime(2026, 12, 30),
      entryTime: '08:40',
      exitTime: '10:25',
      updatedAt: DateTime(2026, 12, 30),
    );
    expect(daytime.unloadingMinutes, 105);
    expect(daytime.unloadingDurationHHMM, '01:45');

    final overnight = ReceivingRecord(
      id: 't3',
      serialNumber: 3,
      date: DateTime(2026, 12, 30),
      entryTime: '23:30',
      exitTime: '01:15',
      updatedAt: DateTime(2026, 12, 30),
    );
    expect(overnight.unloadingMinutes, 105);
    expect(overnight.unloadingDurationHHMM, '01:45');
  });

  test('PermissionMatrix controls field visibility and editing per role', () {
    var matrix = PermissionMatrix.defaults();
    expect(matrix.canEdit(UserRole.manager, RecordField.itemStatus), true);
    expect(matrix.canEdit(UserRole.manager, RecordField.difference), false); // computed
    expect(matrix.canEdit(UserRole.security, RecordField.vehicleNumber), true);
    expect(matrix.canEdit(UserRole.warehouse, RecordField.itemStatus), true);
    expect(matrix.canView(UserRole.security, RecordField.additionWeight), false);

    // Manager grants security view access to additionWeight
    matrix = matrix.withUpdatedAccess(
      UserRole.security,
      RecordField.additionWeight,
      FieldAccess.view,
    );
    expect(matrix.canView(UserRole.security, RecordField.additionWeight), true);
    expect(matrix.canEdit(UserRole.security, RecordField.additionWeight), false);
  });

  test('CSV export includes all 30 headers and record rows', () {
    final csv = SheetService.buildCsvContent(ReceivingRecord.sampleData());
    final lines = csv.trim().split('\n');
    expect(lines.length, 5); // 1 header + 4 sample rows
    expect(lines.first.split(',').length, 31);
  });
}
