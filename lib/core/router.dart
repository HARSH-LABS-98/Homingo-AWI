import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'app_shell.dart';
import 'motion.dart';
import '../features/dashboard_screen.dart';
import '../features/employees_screen.dart';
import '../features/cases_screen.dart';
import '../features/alerts_screen.dart';
import '../features/reports_screen.dart';
import '../features/settings_screen.dart';

final router = GoRouter(
  initialLocation: '/dashboard',
  routes: [
    ShellRoute(
      builder: (context, state, child) => AppShell(location: state.uri.path, child: child),
      routes: [
        GoRoute(path: '/dashboard', builder: (c, s) => const DashboardScreen()),
        GoRoute(path: '/employees', builder: (c, s) => const EmployeesScreen()),
        GoRoute(path: '/cases', builder: (c, s) => const CasesScreen()),
        GoRoute(path: '/alerts', builder: (c, s) => const AlertsScreen()),
        GoRoute(path: '/reports', builder: (c, s) => const ReportsScreen()),
        GoRoute(path: '/settings', builder: (c, s) => const SettingsScreen()),
      ],
    ),
  ],
  pageBuilder: (context, state, child) {
    return CustomTransitionPage(
      key: state.pageKey,
      child: child,
      transitionDuration: Motion.base,
      transitionsBuilder: (context, anim, secondary, page) => Motion.fadeSlide(anim, page),
    );
  },
);
