import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_theme.dart';
import '../providers/app_state.dart';
import 'record_form_screen.dart';

/// قائمة تسجيلات الأمن المطلوب من المخازن إكمالها
class PendingPanel extends StatelessWidget {
  const PendingPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final pending = state.pendingRecords;

    return Container(
      constraints: const BoxConstraints(maxHeight: 220),
      color: AppTheme.pendingBg,
      child: ListView(
        shrinkWrap: true,
        children: [
          ListTile(
            title: Text(
              'مطلوب استكمال ${pending.length} تسجيلة',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            trailing: TextButton.icon(
              onPressed: state.enableNotifications,
              icon: const Icon(Icons.notifications_active_rounded),
              label: const Text('تفعيل الإشعارات'),
            ),
          ),
          for (final r in pending)
            ListTile(
              dense: true,
              leading: const Icon(Icons.local_shipping_outlined),
              title: Text(
                'الأمن سجل سيارة ${r.vehicleNumber} بالخامة ${r.itemName}',
              ),
              subtitle: Text('#${r.serialNumber} — ${r.formattedDate}'),
              trailing: FilledButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => RecordFormScreen(existingRecord: r),
                  ),
                ),
                child: const Text('كمّل البيانات'),
              ),
            ),
        ],
      ),
    );
  }
}
