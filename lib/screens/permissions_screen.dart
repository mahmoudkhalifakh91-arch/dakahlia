import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/record_fields.dart';
import '../core/theme/app_theme.dart';
import '../models/permission_model.dart';
import '../models/user_model.dart';
import '../providers/app_state.dart';

class PermissionsScreen extends StatelessWidget {
  const PermissionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          Container(
            color: Colors.white,
            child: const TabBar(
              labelColor: AppTheme.primaryBlue,
              unselectedLabelColor: AppTheme.textSecondary,
              indicatorColor: AppTheme.accentYellow,
              indicatorWeight: 3.5,
              tabs: [
                Tab(
                  icon: Icon(Icons.view_column_rounded),
                  text: 'صلاحيات الأعمدة (أمن / مخازن)',
                ),
                Tab(
                  icon: Icon(Icons.group_rounded),
                  text: 'إدارة المستخدمين',
                ),
              ],
            ),
          ),
          const Expanded(
            child: TabBarView(
              children: [
                _FieldPermissionsTab(),
                _UsersManagementTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FieldPermissionsTab extends StatelessWidget {
  const _FieldPermissionsTab();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final matrix = state.permissions;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Wrap(
                spacing: 12,
                runSpacing: 10,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'تخصيص صلاحيات كل عمود لأمن البوابة والمخازن',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15.5,
                          color: AppTheme.primaryBlue,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'يمكن للمدير تحديد ما إذا كان العمود (تعديل / عرض فقط / مخفي) لكل قسم، ويتم الحفظ فوراً ومزامنته مع Firebase.',
                        style: TextStyle(color: AppTheme.textSecondary, fontSize: 12.5),
                      ),
                    ],
                  ),
                  OutlinedButton.icon(
                    onPressed: () async {
                      await state.resetPermissionsToDefault();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('تم استعادة الصلاحيات الافتراضية'),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.restore_rounded, size: 18),
                    label: const Text('استعادة الافتراضي'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Card(
              clipBehavior: Clip.antiAlias,
              child: SingleChildScrollView(
                scrollDirection: Axis.vertical,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    headingRowColor: WidgetStateProperty.all(AppTheme.primaryBlue),
                    headingTextStyle: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                    columns: const [
                      DataColumn(label: Text('#')),
                      DataColumn(label: Text('اسم العمود')),
                      DataColumn(label: Text('القسم')),
                      DataColumn(label: Text('أمن البوابة')),
                      DataColumn(label: Text('المخازن')),
                    ],
                    rows: RecordFields.all.map((meta) {
                      final secAccess = matrix.accessFor(UserRole.security, meta.field);
                      final whAccess = matrix.accessFor(UserRole.warehouse, meta.field);
                      return DataRow(
                        cells: [
                          DataCell(Text('${meta.index}')),
                          DataCell(
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  meta.header,
                                  style: const TextStyle(fontWeight: FontWeight.w700),
                                ),
                                if (meta.isComputed) ...[
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppTheme.softYellow,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const Text(
                                      'تلقائي',
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.darkBlue,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          DataCell(
                            Text(
                              meta.section.label,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ),
                          DataCell(
                            _accessSelector(
                              value: secAccess,
                              isComputed: meta.isComputed,
                              onChanged: (val) => state.updateFieldPermission(
                                UserRole.security,
                                meta.field,
                                val,
                              ),
                            ),
                          ),
                          DataCell(
                            _accessSelector(
                              value: whAccess,
                              isComputed: meta.isComputed,
                              onChanged: (val) => state.updateFieldPermission(
                                UserRole.warehouse,
                                meta.field,
                                val,
                              ),
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _accessSelector({
    required FieldAccess value,
    required bool isComputed,
    required ValueChanged<FieldAccess> onChanged,
  }) {
    final options = isComputed
        ? [FieldAccess.view, FieldAccess.hidden]
        : FieldAccess.values;
    return SegmentedButton<FieldAccess>(
      showSelectedIcon: false,
      style: ButtonStyle(
        visualDensity: VisualDensity.compact,
        textStyle: WidgetStateProperty.all(
          const TextStyle(fontFamily: 'Plex', fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ),
      segments: options
          .map(
            (opt) => ButtonSegment<FieldAccess>(
              value: opt,
              label: Text(opt.label),
            ),
          )
          .toList(),
      selected: {options.contains(value) ? value : FieldAccess.view},
      onSelectionChanged: (set) => onChanged(set.first),
    );
  }
}

class _UsersManagementTab extends StatelessWidget {
  const _UsersManagementTab();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final users = state.users;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'إجمالي المستخدمين: ${users.length}',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => _showUserDialog(context, state),
                icon: const Icon(Icons.person_add_alt_1_rounded),
                label: const Text('إضافة مستخدم'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.separated(
              itemCount: users.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final user = users[index];
                final roleColor = user.role == UserRole.manager
                    ? AppTheme.primaryBlue
                    : user.role == UserRole.security
                        ? const Color(0xFF0E7490)
                        : AppTheme.acceptedGreen;
                final isSelf = user.id == state.currentUser?.id;

                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: roleColor.withValues(alpha: 0.12),
                      child: Icon(
                        user.role == UserRole.manager
                            ? Icons.admin_panel_settings_rounded
                            : user.role == UserRole.security
                                ? Icons.security_rounded
                                : Icons.warehouse_rounded,
                        color: roleColor,
                      ),
                    ),
                    title: Row(
                      children: [
                        Text(
                          user.name,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: roleColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            user.role.label,
                            style: TextStyle(
                              fontSize: 11.5,
                              color: roleColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    subtitle: Text(
                      'اسم المستخدم: ${user.username}  •  الهاتف: ${user.phone.isEmpty ? '-' : user.phone}',
                      style: const TextStyle(fontSize: 12.5),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Switch(
                          value: user.isActive,
                          onChanged: isSelf
                              ? null
                              : (_) => state.toggleUserActive(user.id),
                        ),
                        IconButton(
                          tooltip: 'تعديل',
                          icon: const Icon(
                            Icons.edit_outlined,
                            color: AppTheme.primaryBlue,
                          ),
                          onPressed: () =>
                              _showUserDialog(context, state, existing: user),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showUserDialog(
    BuildContext context,
    AppState state, {
    AppUser? existing,
  }) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final userCtrl = TextEditingController(text: existing?.username ?? '');
    final passCtrl = TextEditingController();
    final phoneCtrl = TextEditingController(text: existing?.phone ?? '');
    var role = existing?.role ?? UserRole.security;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(existing == null ? 'إضافة مستخدم جديد' : 'تعديل بيانات المستخدم'),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'الاسم الكامل'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: userCtrl,
                  readOnly: existing != null,
                  decoration: const InputDecoration(labelText: 'اسم المستخدم (للدخول)'),
                ),
                const SizedBox(height: 12),
                if (existing == null) ...[
                  TextField(
                    controller: passCtrl,
                    decoration: const InputDecoration(
                      labelText: 'كلمة المرور (6 أحرف على الأقل)',
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                TextField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'رقم الهاتف'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<UserRole>(
                  initialValue: role,
                  decoration: const InputDecoration(labelText: 'الدور / الصلاحية'),
                  items: UserRole.values
                      .map((r) => DropdownMenuItem(value: r, child: Text(r.label)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setLocal(() => role = v);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (nameCtrl.text.trim().isEmpty ||
                    userCtrl.text.trim().isEmpty ||
                    (existing == null && passCtrl.text.trim().isEmpty)) {
                  return;
                }
                final user = AppUser(
                  id: existing?.id ?? 'u_${DateTime.now().millisecondsSinceEpoch}',
                  name: nameCtrl.text.trim(),
                  username: userCtrl.text.trim(),
                  password: passCtrl.text.trim(),
                  role: role,
                  phone: phoneCtrl.text.trim(),
                  isActive: existing?.isActive ?? true,
                  createdAt: existing?.createdAt ?? DateTime.now(),
                );
                final error = await state.saveUser(user);
                if (!ctx.mounted) return;
                if (error != null) {
                  ScaffoldMessenger.of(ctx)
                      .showSnackBar(SnackBar(content: Text(error)));
                  return;
                }
                Navigator.pop(ctx);
              },
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
  }
}
