import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'theme.dart';
import 'motion.dart';

/// Responsive shell: NavigationBar on phones (<640), rail on tablets,
/// extended rail on desktop (>=1024).
class AppShell extends StatelessWidget {
  final Widget child;
  final String location;
  const AppShell({super.key, required this.child, required this.location});

  static const _destinations = [
    (icon: Icons.space_dashboard_outlined, selectedIcon: Icons.space_dashboard, label: 'Dashboard', route: '/dashboard'),
    (icon: Icons.smart_toy_outlined, selectedIcon: Icons.smart_toy, label: 'Employees', route: '/employees'),
    (icon: Icons.folder_open_outlined, selectedIcon: Icons.folder_open, label: 'Cases', route: '/cases'),
    (icon: Icons.notifications_outlined, selectedIcon: Icons.notifications, label: 'Alerts', route: '/alerts'),
    (icon: Icons.description_outlined, selectedIcon: Icons.description, label: 'Reports', route: '/reports'),
    (icon: Icons.settings_outlined, selectedIcon: Icons.settings, label: 'Settings', route: '/settings'),
  ];

  int get _index => _destinations.indexWhere((d) => location.startsWith(d.route)).clamp(0, _destinations.length - 1);

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final body = AnimatedSwitcher(
      duration: Motion.d(context, Motion.base),
      switchInCurve: Motion.easeOut,
      child: KeyedSubtree(key: ValueKey(location), child: child),
    );

    if (width < 640) {
      return Scaffold(
        body: SafeArea(child: body),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => context.go(_destinations[i].route),
          destinations: [
            for (final d in _destinations.take(5))
              NavigationDestination(icon: Icon(d.icon), selectedIcon: Icon(d.selectedIcon), label: d.label),
          ],
        ),
      );
    }

    final extended = width >= 1024;
    return Scaffold(
      body: SafeArea(
        child: Row(children: [
          NavigationRail(
            extended: extended,
            minExtendedWidth: 190,
            selectedIndex: _index,
            onDestinationSelected: (i) => context.go(_destinations[i].route),
            leading: Padding(
              padding: const EdgeInsets.only(top: AwiSpacing.md, bottom: AwiSpacing.lg),
              child: Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  color: AwiColors.tint(AwiColors.mist, 0.14),
                  borderRadius: BorderRadius.circular(AwiRadii.control),
                  border: Border.all(color: AwiColors.glassBorder),
                ),
                child: const Icon(Icons.hub_outlined, size: 20, color: AwiColors.mistBright),
              ),
            ),
            destinations: [
              for (final d in _destinations)
                NavigationRailDestination(icon: Icon(d.icon), selectedIcon: Icon(d.selectedIcon), label: Text(d.label)),
            ],
          ),
          const VerticalDivider(width: 1, color: AwiColors.hairline),
          Expanded(child: body),
        ]),
      ),
    );
  }
}
