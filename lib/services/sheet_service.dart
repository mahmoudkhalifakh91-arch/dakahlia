import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/constants/record_fields.dart';
import '../models/receiving_record.dart';

/// حفظ البيانات في Google Sheets عن طريق Apps Script
class SheetService {
  static Future<void> push({
    required String url,
    required String idToken,
    required List<ReceivingRecord> records,
  }) async {
    final sorted = [...records]
      ..sort((a, b) => a.serialNumber.compareTo(b.serialNumber));
    // text/plain يمنع طلب CORS التمهيدي الذي لا يدعمه Apps Script
    final response = await http
        .post(
          Uri.parse(url),
          headers: {'Content-Type': 'text/plain;charset=utf-8'},
          body: jsonEncode({
            'idToken': idToken,
            'headers': RecordFields.headers,
            'rows': sorted.map((r) => r.toCsvRow()).toList(),
          }),
        )
        .timeout(const Duration(seconds: 40));
    final result = jsonDecode(response.body) as Map<String, dynamic>;
    if (result['ok'] != true) throw Exception(result['error']);
  }

  static String buildCsvContent(List<ReceivingRecord> records) {
    final rows = [RecordFields.headers, ...records.map((r) => r.toCsvRow())];
    return rows.map((row) => '${row.map(_escape).join(',')}\n').join();
  }

  static String _escape(String value) {
    if (value.contains(',') || value.contains('"') || value.contains('\n')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }
}
