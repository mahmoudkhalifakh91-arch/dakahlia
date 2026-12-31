import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../core/constants/record_fields.dart';
import '../core/theme/app_theme.dart';
import '../models/receiving_record.dart';
import '../models/user_model.dart';
import '../providers/app_state.dart';
import 'record_form_screen.dart';

class RecordsTableScreen extends StatelessWidget {
  const RecordsTableScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final visibleFields = state.visibleFields;
    final records = state.filteredRecords;
    final isManager = state.currentRole == UserRole.manager;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // شريط البحث والفلاتر والإجراءات
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  SizedBox(
                    width: 280,
                    child: TextField(
                      onChanged: state.setSearchQuery,
                      decoration: const InputDecoration(
                        hintText: 'بحث برقم البوليصة، الصنف، المورد، السيارة...',
                        prefixIcon: Icon(Icons.search_rounded),
                        isDense: true,
                      ),
                    ),
                  ),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _dropdownFilter(
                        label: 'حالة الصنف',
                        value: state.statusFilter,
                        items: ['الكل', ...RecordFields.itemStatuses],
                        onChanged: (v) {
                          if (v != null) state.setStatusFilter(v);
                        },
                      ),
                      _dropdownFilter(
                        label: 'الوردية',
                        value: state.shiftFilter,
                        items: ['الكل', ...RecordFields.shifts],
                        onChanged: (v) {
                          if (v != null) state.setShiftFilter(v);
                        },
                      ),
                      OutlinedButton.icon(
                        onPressed: () => _showCsvExportDialog(context, state),
                        icon: const Icon(Icons.download_rounded, size: 18),
                        label: const Text('تصدير CSV'),
                      ),
                      ElevatedButton.icon(
                        onPressed: !state.canCreateRecord
                      ? null
                      : () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const RecordFormScreen(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.add_rounded, size: 20),
                        label: const Text('إضافة سجل'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // شريط معلومات مختصر
          Row(
            children: [
              Text(
                'عدد النتائج: ${records.length} سجل  •  الأعمدة المعروضة: ${visibleFields.length} من 30',
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              const Icon(Icons.swap_horiz_rounded, size: 16, color: AppTheme.textSecondary),
              const SizedBox(width: 4),
              const Text(
                'مرر أفقياً لعرض جميع الأعمدة',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // الجدول الكامل
          Expanded(
            child: Card(
              clipBehavior: Clip.antiAlias,
              child: records.isEmpty
                  ? const Center(
                      child: Text(
                        'لا توجد سجلات مطابقة لمعايير البحث الحالية.',
                        style: TextStyle(color: AppTheme.textSecondary, fontSize: 15),
                      ),
                    )
                  : Scrollbar(
                      thumbVisibility: true,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.vertical,
                        child: Scrollbar(
                          thumbVisibility: true,
                          notificationPredicate: (n) => n.depth == 1,
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: DataTable(
                              headingRowColor: WidgetStateProperty.all(
                                AppTheme.primaryBlue,
                              ),
                              headingTextStyle: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                              dataRowMinHeight: 48,
                              dataRowMaxHeight: 56,
                              columnSpacing: 22,
                              horizontalMargin: 16,
                              dividerThickness: 0.7,
                              columns: [
                                const DataColumn(label: Text('إجراءات')),
                                ...visibleFields.map(
                                  (meta) => DataColumn(
                                    label: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(meta.header),
                                        if (meta.isComputed &&
                                            meta.field != RecordField.serialNumber) ...[
                                          const SizedBox(width: 4),
                                          const Tooltip(
                                            message: 'محسوب تلقائياً',
                                            child: Icon(
                                              Icons.auto_awesome,
                                              size: 13,
                                              color: AppTheme.accentYellow,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                              rows: List.generate(records.length, (i) {
                                final rec = records[i];
                                final isEven = i.isEven;
                                return DataRow(
                                  color: WidgetStateProperty.all(
                                    isEven ? Colors.white : const Color(0xFFF7FAFC),
                                  ),
                                  cells: [
                                    DataCell(
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          IconButton(
                                            tooltip: 'عرض / تعديل',
                                            icon: const Icon(
                                              Icons.edit_outlined,
                                              color: AppTheme.primaryBlue,
                                              size: 20,
                                            ),
                                            onPressed: () {
                                              Navigator.of(context).push(
                                                MaterialPageRoute(
                                                  builder: (_) => RecordFormScreen(
                                                    existingRecord: rec,
                                                  ),
                                                ),
                                              );
                                            },
                                          ),
                                          if (isManager)
                                            IconButton(
                                              tooltip: 'حذف',
                                              icon: const Icon(
                                                Icons.delete_outline_rounded,
                                                color: AppTheme.rejectedRed,
                                                size: 20,
                                              ),
                                              onPressed: () =>
                                                  _confirmDelete(context, state, rec),
                                            ),
                                        ],
                                      ),
                                    ),
                                    ...visibleFields.map(
                                      (meta) => DataCell(
                                        _buildCellContent(rec, meta),
                                      ),
                                    ),
                                  ],
                                );
                              }),
                            ),
                          ),
                        ),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCellContent(ReceivingRecord rec, FieldMeta meta) {
    final text = rec.displayValue(meta.field);

    if (meta.field == RecordField.itemStatus) {
      final color = text == 'مقبول'
          ? AppTheme.acceptedGreen
          : text == 'مرفوض'
              ? AppTheme.rejectedRed
              : AppTheme.pendingAmber;
      final bg = text == 'مقبول'
          ? AppTheme.acceptedBg
          : text == 'مرفوض'
              ? AppTheme.rejectedBg
              : AppTheme.pendingBg;
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w700,
            fontSize: 12.5,
          ),
        ),
      );
    }

    if (meta.field == RecordField.difference) {
      final diff = rec.difference;
      if (diff == null) return const Text('-');
      final color = diff == 0
          ? AppTheme.acceptedGreen
          : diff.abs() <= 0.1
              ? AppTheme.pendingAmber
              : AppTheme.rejectedRed;
      return Text(
        text,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w800,
        ),
      );
    }

    if (meta.field == RecordField.unloadingDuration) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: AppTheme.primaryBlue.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          text,
          style: const TextStyle(
            color: AppTheme.primaryBlue,
            fontWeight: FontWeight.w700,
            fontSize: 12.5,
          ),
        ),
      );
    }

    if (meta.field == RecordField.serialNumber) {
      return Text(
        text,
        style: const TextStyle(fontWeight: FontWeight.w800, color: AppTheme.primaryBlue),
      );
    }

    return Text(
      text.isEmpty ? '-' : text,
      style: const TextStyle(fontSize: 13, color: AppTheme.textPrimary),
    );
  }

  Widget _dropdownFilter({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return SizedBox(
      width: 155,
      child: DropdownButtonFormField<String>(
        initialValue: value,
        isDense: true,
        decoration: InputDecoration(
          labelText: label,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        ),
        items: items
            .map((e) => DropdownMenuItem(value: e, child: Text(e, style: const TextStyle(fontSize: 13))))
            .toList(),
        onChanged: onChanged,
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    AppState state,
    ReceivingRecord rec,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: Text('هل تريد حذف السجل رقم #${rec.serialNumber} (${rec.itemName})؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.rejectedRed),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await state.deleteRecord(rec.id);
    }
  }

  Future<void> _showCsvExportDialog(BuildContext context, AppState state) async {
    final csv = state.generateCsv();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.table_view_rounded, color: AppTheme.primaryBlue),
            SizedBox(width: 8),
            Text('تصدير جدول البيانات (CSV)'),
          ],
        ),
        content: SizedBox(
          width: 600,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'تم تجهيز الملف بجميع الـ 30 عمود بنفس الترتيب المطلوب ومتوافق مع Excel و Google Sheets:',
                style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 12),
              Container(
                constraints: const BoxConstraints(maxHeight: 220),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF6F8FA),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppTheme.borderColor),
                ),
                child: SingleChildScrollView(
                  child: SelectableText(
                    csv,
                    textDirection: TextDirection.rtl,
                    style: const TextStyle(fontSize: 11.5, fontFamily: 'monospace'),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إغلاق'),
          ),
          OutlinedButton.icon(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: csv));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تم نسخ محتوى CSV إلى الحافظة بنجاح')),
              );
              Navigator.pop(ctx);
            },
            icon: const Icon(Icons.copy_rounded, size: 18),
            label: const Text('نسخ CSV'),
          ),
          if (state.isSheetLinked)
            ElevatedButton.icon(
              onPressed: () async {
                Navigator.pop(ctx);
                final ok = await state.syncSheet();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        ok
                            ? 'تم حفظ البيانات في Google Sheet'
                            : (state.lastError ?? 'تعذر الرفع'),
                      ),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.cloud_upload_rounded, size: 18),
              label: const Text('حفظ في Google Sheet'),
            ),
        ],
      ),
    );
  }
}
