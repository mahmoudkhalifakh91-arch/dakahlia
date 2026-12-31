import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_theme.dart';
import '../models/user_model.dart';
import '../providers/app_state.dart';

class SheetSettingsScreen extends StatefulWidget {
  const SheetSettingsScreen({super.key});

  @override
  State<SheetSettingsScreen> createState() => _SheetSettingsScreenState();
}

class _SheetSettingsScreenState extends State<SheetSettingsScreen> {
  late final TextEditingController _urlCtrl =
      TextEditingController(text: context.read<AppState>().sheetUrl);

  @override
  void dispose() {
    _urlCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final state = context.read<AppState>();
    final error = await state.saveSheetUrl(_urlCtrl.text);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(error ?? 'تم حفظ اللينك')));
    if (error == null) await state.syncSheet();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final isManager = state.currentRole == UserRole.manager;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          state.isSheetLinked ? 'Google Sheet مربوط' : 'Google Sheet غير مربوط',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppTheme.primaryBlue,
          ),
        ),
        const SizedBox(height: 16),
        if (isManager) ...[
          TextField(
            controller: _urlCtrl,
            textDirection: TextDirection.ltr,
            decoration: const InputDecoration(
              labelText: 'لينك Apps Script (ينتهي بـ /exec)',
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton(onPressed: _save, child: const Text('حفظ اللينك')),
          const SizedBox(height: 10),
        ],
        ElevatedButton.icon(
          onPressed: state.isSheetLinked && !state.isSyncing
              ? state.syncSheet
              : null,
          icon: const Icon(Icons.sync_rounded),
          label: Text(state.isSyncing ? 'جارٍ الحفظ...' : 'حفظ كل البيانات الآن'),
        ),
        const SizedBox(height: 12),
        if (state.lastSyncTime != null)
          Text('آخر حفظ: ${state.lastSyncTime.toString().substring(0, 19)}'),
        if (state.lastError != null)
          Text(
            state.lastError!,
            style: const TextStyle(color: AppTheme.rejectedRed),
          ),
      ],
    );
  }
}
