import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_theme.dart';
import '../models/user_model.dart';
import '../providers/app_state.dart';
import 'dashboard_screen.dart';
import 'sheet_settings_screen.dart';
import 'pending_panel.dart';
import 'permissions_screen.dart';
import 'records_table_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final isManager = state.currentRole == UserRole.manager;
    final isWide = MediaQuery.of(context).size.width >= 900;

    final destinations = <_NavItem>[
      const _NavItem(
        label: 'لوحة التحكم',
        icon: Icons.dashboard_outlined,
        selectedIcon: Icons.dashboard_rounded,
      ),
      const _NavItem(
        label: 'سجل الاستلام',
        icon: Icons.table_chart_outlined,
        selectedIcon: Icons.table_chart_rounded,
      ),
      if (isManager)
        const _NavItem(
          label: 'الصلاحيات',
          icon: Icons.admin_panel_settings_outlined,
          selectedIcon: Icons.admin_panel_settings_rounded,
        ),
      const _NavItem(
        label: 'Google Sheet',
        icon: Icons.cloud_outlined,
        selectedIcon: Icons.cloud_done_rounded,
      ),
    ];

    if (_selectedIndex >= destinations.length) {
      _selectedIndex = 0;
    }

    final pages = <Widget>[
      DashboardScreen(
        onOpenRecords: () => setState(() => _selectedIndex = 1),
      ),
      const RecordsTableScreen(),
      if (isManager) const PermissionsScreen(),
      const SheetSettingsScreen(),
    ];

    final showPending = state.currentRole == UserRole.warehouse &&
        state.pendingRecords.isNotEmpty;
    Widget content = pages[_selectedIndex];
    if (showPending) {
      content = Column(
        children: [const PendingPanel(), Expanded(child: content)],
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Image.asset(
                'assets/images/logo.jpg',
                height: 28,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(width: 12),
            const Flexible(
              child: Text(
                'نظام البوابة والمخازن',
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          // شارة حالة Google Sheet
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => setState(() => _selectedIndex = destinations.length - 1),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      state.isSheetLinked
                          ? Icons.cloud_done_rounded
                          : Icons.cloud_off_rounded,
                      size: 16,
                      color: state.isSheetLinked
                          ? AppTheme.accentYellow
                          : Colors.white70,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      state.isSheetLinked ? 'الشيت مربوط' : 'بدون شيت',
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // شارة الدور الحالي
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.accentYellow,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  state.currentRole.label,
                  style: const TextStyle(
                    color: AppTheme.darkBlue,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: 'تسجيل الخروج',
            icon: const Icon(Icons.logout_rounded),
            onPressed: () => state.logout(),
          ),
        ],
      ),
      body: isWide
          ? Row(
              children: [
                NavigationRail(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: (i) => setState(() => _selectedIndex = i),
                  labelType: NavigationRailLabelType.all,
                  backgroundColor: Colors.white,
                  indicatorColor: AppTheme.primaryBlue.withValues(alpha: 0.12),
                  selectedIconTheme: const IconThemeData(color: AppTheme.primaryBlue),
                  selectedLabelTextStyle: const TextStyle(
                    color: AppTheme.primaryBlue,
                    fontWeight: FontWeight.w700,
                  ),
                  destinations: destinations
                      .map(
                        (d) => NavigationRailDestination(
                          icon: Icon(d.icon),
                          selectedIcon: Icon(d.selectedIcon),
                          label: Text(d.label),
                        ),
                      )
                      .toList(),
                ),
                const VerticalDivider(width: 1),
                Expanded(child: content),
              ],
            )
          : content,
      bottomNavigationBar: isWide
          ? null
          : NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (i) => setState(() => _selectedIndex = i),
              destinations: destinations
                  .map(
                    (d) => NavigationDestination(
                      icon: Icon(d.icon),
                      selectedIcon: Icon(d.selectedIcon),
                      label: d.label,
                    ),
                  )
                  .toList(),
            ),
    );
  }
}

class _NavItem {
  final String label;
  final IconData icon;
  final IconData selectedIcon;

  const _NavItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });
}
