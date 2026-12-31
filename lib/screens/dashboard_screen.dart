import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/record_fields.dart';
import '../core/theme/app_theme.dart';
import '../models/receiving_record.dart';
import '../providers/app_state.dart';
import 'record_form_screen.dart';

class DashboardScreen extends StatelessWidget {
  final VoidCallback onOpenRecords;

  const DashboardScreen({super.key, required this.onOpenRecords});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final records = state.allRecords;
    final total = state.totalCount;
    final accepted = state.acceptedCount;
    final rejected = state.rejectedCount;
    final pending = state.pendingCount;
    final inside = state.insideFactoryCount;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ترحيب وملخص الدور
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.primaryBlue, AppTheme.lightBlue],
                begin: Alignment.centerRight,
                end: Alignment.centerLeft,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Wrap(
              spacing: 16,
              runSpacing: 12,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'مرحباً، ${state.currentUser?.name ?? ''}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'الصلاحية الحالية: ${state.currentRole.label}  •  الأعمدة المتاحة لك: ${state.visibleFields.length} من 30 عمود',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 13.5,
                      ),
                    ),
                  ],
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.accentYellow,
                    foregroundColor: AppTheme.darkBlue,
                  ),
                  onPressed: !state.canCreateRecord
                      ? null
                      : () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const RecordFormScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.add_circle_outline_rounded),
                  label: const Text('تسجيل حركة جديدة'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // بطاقات المؤشرات الرئيسية KPIs
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final crossAxisCount = width >= 1100
                  ? 5
                  : width >= 720
                      ? 3
                      : 2;
              return GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.55,
                children: [
                  _kpiCard(
                    title: 'إجمالي السجلات',
                    value: '$total',
                    icon: Icons.inventory_2_rounded,
                    color: AppTheme.primaryBlue,
                  ),
                  _kpiCard(
                    title: 'مقبول',
                    value: '$accepted',
                    icon: Icons.check_circle_rounded,
                    color: AppTheme.acceptedGreen,
                  ),
                  _kpiCard(
                    title: 'تحت الفحص',
                    value: '$pending',
                    icon: Icons.hourglass_top_rounded,
                    color: AppTheme.pendingAmber,
                  ),
                  _kpiCard(
                    title: 'مرفوض',
                    value: '$rejected',
                    icon: Icons.cancel_rounded,
                    color: AppTheme.rejectedRed,
                  ),
                  _kpiCard(
                    title: 'سيارات داخل المصنع',
                    value: '$inside',
                    icon: Icons.local_shipping_rounded,
                    color: const Color(0xFF0E7490),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 20),

          // شريط توزيع حالة الأصناف + فرق الأوزان
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 820;
              final distributionCard = Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'توزيع حالة الأصناف',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _statusBar('مقبول', accepted, total, AppTheme.acceptedGreen),
                      const SizedBox(height: 12),
                      _statusBar('تحت الفحص', pending, total, AppTheme.pendingAmber),
                      const SizedBox(height: 12),
                      _statusBar('مرفوض', rejected, total, AppTheme.rejectedRed),
                    ],
                  ),
                ),
              );

              final diffCard = Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'ملخص فرق الأوزان والمزامنة',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryBlue.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.scale_rounded,
                              color: AppTheme.primaryBlue,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'إجمالي الفرق (البوليصة - كارتة الميزان)',
                                  style: TextStyle(
                                    color: AppTheme.textSecondary,
                                    fontSize: 12.5,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  state.canView(RecordField.difference)
                                      ? state.totalDifference.toStringAsFixed(3)
                                      : 'مخفي حسب الصلاحية',
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    color: state.canView(RecordField.difference)
                                        ? AppTheme.textPrimary
                                        : AppTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 26),
                      Row(
                        children: [
                          Icon(
                            state.isSheetLinked
                                ? Icons.cloud_done_rounded
                                : Icons.cloud_queue_rounded,
                            color: state.isSheetLinked
                                ? AppTheme.acceptedGreen
                                : AppTheme.pendingAmber,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              state.isSheetLinked
                                  ? 'البيانات بتتحفظ في Google Sheet'
                                  : 'Google Sheet غير مربوط بعد',
                              style: const TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 12.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );

              if (isWide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: distributionCard),
                    const SizedBox(width: 14),
                    Expanded(child: diffCard),
                  ],
                );
              }
              return Column(
                children: [
                  distributionCard,
                  const SizedBox(height: 14),
                  diffCard,
                ],
              );
            },
          ),
          const SizedBox(height: 20),

          // أحدث الحركات
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'أحدث حركات الاستلام والبوابة',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: onOpenRecords,
                        icon: const Icon(Icons.table_chart_outlined, size: 18),
                        label: const Text('عرض الجدول الكامل'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (records.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 28),
                      child: Center(
                        child: Text(
                          'لا توجد سجلات حتى الآن. ابدأ بإضافة حركة جديدة.',
                          style: TextStyle(color: AppTheme.textSecondary),
                        ),
                      ),
                    )
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: records.take(5).length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final rec = records[index];
                        return _recentTile(context, rec);
                      },
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _kpiCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 18),
                ),
              ],
            ),
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 26,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusBar(String label, int count, int total, Color color) {
    final ratio = total == 0 ? 0.0 : count / total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
            Text(
              '$count (${(ratio * 100).toStringAsFixed(0)}%)',
              style: TextStyle(color: color, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 8,
            backgroundColor: AppTheme.borderColor.withValues(alpha: 0.5),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }

  Widget _recentTile(BuildContext context, ReceivingRecord rec) {
    final statusColor = rec.itemStatus == 'مقبول'
        ? AppTheme.acceptedGreen
        : rec.itemStatus == 'مرفوض'
            ? AppTheme.rejectedRed
            : AppTheme.pendingAmber;
    final statusBg = rec.itemStatus == 'مقبول'
        ? AppTheme.acceptedBg
        : rec.itemStatus == 'مرفوض'
            ? AppTheme.rejectedBg
            : AppTheme.pendingBg;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
      leading: CircleAvatar(
        backgroundColor: AppTheme.primaryBlue.withValues(alpha: 0.1),
        child: Text(
          '#${rec.serialNumber}',
          style: const TextStyle(
            color: AppTheme.primaryBlue,
            fontWeight: FontWeight.w800,
            fontSize: 12,
          ),
        ),
      ),
      title: Text(
        '${rec.itemName.isEmpty ? 'صنف غير محدد' : rec.itemName}  •  ${rec.vehicleNumber}',
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
      ),
      subtitle: Text(
        '${rec.formattedDate}  |  المورد: ${rec.supplierName.isEmpty ? '-' : rec.supplierName}  |  مدة التفريغ: ${rec.unloadingDurationText}',
        style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
      ),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: statusBg,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          rec.itemStatus,
          style: TextStyle(
            color: statusColor,
            fontWeight: FontWeight.w700,
            fontSize: 12,
          ),
        ),
      ),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => RecordFormScreen(existingRecord: rec),
          ),
        );
      },
    );
  }
}
