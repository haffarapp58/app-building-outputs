import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../core/theme.dart';
import '../core/widgets.dart';
import 'admin_activity.dart';
import 'admin_overview.dart';
import 'admin_requests.dart';
import 'admin_transfers.dart';
import 'admin_users.dart';

class AdminShell extends StatefulWidget {
  final AppState state;

  const AdminShell({super.key, required this.state});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _section = 0;

  static const List<String> _railLabels = [
    'نظرة عامة',
    'المستخدمون',
    'الطلبات',
    'التحويلات',
    'سجل النشاط',
  ];

  static const List<String> _shortLabels = [
    'نظرة',
    'حسابات',
    'طلبات',
    'تحويلات',
    'سجل',
  ];

  void _select(int index) {
    if (_section == index) return;
    setState(() => _section = index);
  }

  void _confirmLogout() {
    showConfirmDialog(
      context,
      title: 'إنهاء جلسة الإدارة',
      message: 'هل تريد تسجيل الخروج من لوحة الإدارة؟ ستحتاج إلى إدخال بيانات الدخول مجدداً.',
      confirmLabel: 'تسجيل الخروج',
      destructive: true,
      onConfirm: () async {
        widget.state.adminLogout();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.state,
      builder: (context, _) {
        final ColorScheme scheme = context.colors;
        final List<Widget> pages = [
          AdminOverviewPage(state: widget.state, onOpenSection: _select),
          AdminUsersPage(state: widget.state),
          AdminRequestsPage(state: widget.state),
          AdminTransfersPage(state: widget.state),
          AdminActivityPage(state: widget.state),
        ];

        return LayoutBuilder(
          builder: (context, constraints) {
            final bool wide = constraints.maxWidth >= 1024;
            final bool extended = constraints.maxWidth >= 1260;

            return Scaffold(
              appBar: AppBar(
                toolbarHeight: 66,
                titleSpacing: 14,
                title: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SodaLogo(size: 35),
                    const SizedBox(width: 9),
                    Flexible(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: AlignmentDirectional.centerStart,
                            child: Text(
                              'SODA BANK',
                              maxLines: 1,
                              style: context.texts.titleMedium?.copyWith(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.2,
                                height: 1.15,
                              ),
                            ),
                          ),
                          const SizedBox(height: 2),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: AlignmentDirectional.centerStart,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.shield_rounded, size: 12.5, color: context.goldColor),
                                const SizedBox(width: 3),
                                Text(
                                  'لوحة الإدارة',
                                  maxLines: 1,
                                  style: context.texts.labelSmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 11.5,
                                    height: 1.2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                actions: [
                  IconButton(
                    tooltip: 'تحديث البيانات',
                    onPressed: () {
                      widget.state.refresh();
                      showSodaSnack(context, 'تم تحديث بيانات اللوحة');
                    },
                    icon: const Icon(Icons.refresh_rounded),
                  ),
                  IconButton(
                    tooltip: 'تسجيل الخروج',
                    onPressed: _confirmLogout,
                    icon: const Icon(Icons.logout_rounded),
                  ),
                  const SizedBox(width: 6),
                ],
              ),
              body: wide
                  ? Row(
                      children: [
                        NavigationRail(
                          selectedIndex: _section,
                          onDestinationSelected: _select,
                          extended: extended,
                          minWidth: 76,
                          labelType: extended
                              ? NavigationRailLabelType.none
                              : NavigationRailLabelType.all,
                          groupAlignment: -0.82,
                          destinations: [
                            for (int i = 0; i < _railLabels.length; i++)
                              NavigationRailDestination(
                                icon: Icon(_railIcon(i, false)),
                                selectedIcon: Icon(_railIcon(i, true)),
                                label: Text(_railLabels[i]),
                              ),
                          ],
                        ),
                        VerticalDivider(
                          width: 1,
                          thickness: 1,
                          color: scheme.outlineVariant.withValues(alpha: 0.5),
                        ),
                        Expanded(
                          child: IndexedStack(
                            index: _section,
                            children: pages,
                          ),
                        ),
                      ],
                    )
                  : IndexedStack(
                      index: _section,
                      children: pages,
                    ),
              bottomNavigationBar: wide
                  ? null
                  : NavigationBar(
                      selectedIndex: _section,
                      onDestinationSelected: _select,
                      destinations: [
                        for (int i = 0; i < _shortLabels.length; i++)
                          NavigationDestination(
                            icon: Icon(_railIcon(i, false)),
                            selectedIcon: Icon(_railIcon(i, true)),
                            label: _shortLabels[i],
                          ),
                      ],
                    ),
            );
          },
        );
      },
    );
  }

  IconData _railIcon(int index, bool selected) {
    switch (index) {
      case 0:
        return selected ? Icons.dashboard_rounded : Icons.dashboard_outlined;
      case 1:
        return selected ? Icons.group_rounded : Icons.group_outlined;
      case 2:
        return selected ? Icons.fact_check_rounded : Icons.fact_check_outlined;
      case 3:
        return Icons.swap_horiz_rounded;
      default:
        return Icons.history_rounded;
    }
  }
}
