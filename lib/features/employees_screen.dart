import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme.dart';
import '../data/providers.dart';
import '../widgets/glass.dart';
import 'dashboard_screen.dart' show SampleDataBadge;

class EmployeesScreen extends ConsumerWidget {
  const EmployeesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final employees = ref.watch(employeesProvider);
    return employees.when(
      loading: () => ListView(padding: const EdgeInsets.all(AwiSpacing.xl), children: [
        for (var i = 0; i < 5; i++) ...[const ShimmerBox(width: double.infinity, height: 96), const SizedBox(height: AwiSpacing.md)],
      ]),
      error: (e, _) => const EmptyState(title: 'Could not load employees', hint: 'Retry from the dashboard refresh control.'),
      data: (list) => RefreshIndicator(
        color: AwiColors.mist,
        onRefresh: () async => ref.invalidate(employeesProvider),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AwiSpacing.xl),
          children: [
            Row(children: [
              Expanded(child: Text('Your AI employees', style: Theme.of(context).textTheme.headlineSmall)),
              const SampleDataBadge(),
            ]),
            const SizedBox(height: AwiSpacing.xs),
            Text('Cloud employees keep working when this app is closed.', style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: AwiSpacing.lg),
            for (final (i, e) in list.indexed)
              Entrance(index: i, child: Padding(
                padding: const EdgeInsets.only(bottom: AwiSpacing.md),
                child: GlassCard(
                  onTap: () => _openDetail(context, e.id),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(e.name, style: Theme.of(context).textTheme.titleLarge!.copyWith(fontSize: 18)),
                        Text(e.role, style: Theme.of(context).textTheme.labelSmall),
                      ])),
                      StatusChip.fromEmployee(e.status),
                    ]),
                    const SizedBox(height: AwiSpacing.sm),
                    Text(e.currentFocus, style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: AwiSpacing.sm),
                    Text(e.tasksCompletedToday.toString() + ' tasks today   |   ' + e.openCases.toString() + ' open cases',
                        style: Theme.of(context).textTheme.labelSmall),
                  ]),
                ),
              )),
          ],
        ),
      ),
    );
  }

  void _openDetail(BuildContext context, String id) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AwiColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AwiRadii.sheet))),
      builder: (_) => _EmployeeDetailSheet(employeeId: id),
    );
  }
}

class _EmployeeDetailSheet extends ConsumerWidget {
  final String employeeId;
  const _EmployeeDetailSheet({required this.employeeId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final e = ref.watch(employeeProvider(employeeId));
    return SafeArea(
      child: e.when(
        loading: () => const Padding(padding: EdgeInsets.all(AwiSpacing.xl), child: ShimmerBox(width: double.infinity, height: 120)),
        error: (err, _) => const Padding(padding: EdgeInsets.all(AwiSpacing.xl), child: EmptyState(title: 'Could not load employee', hint: 'Close and try again.')),
        data: (emp) => Padding(
          padding: const EdgeInsets.all(AwiSpacing.xl),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(emp.name, style: Theme.of(context).textTheme.titleLarge),
                Text(emp.role, style: Theme.of(context).textTheme.labelSmall),
              ])),
              StatusChip.fromEmployee(emp.status),
            ]),
            const SizedBox(height: AwiSpacing.md),
            const SectionHeader(title: 'Tools & permissions'),
            ...emp.tools.map((t) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(children: [
                const Icon(Icons.key_outlined, size: 14, color: AwiColors.mistDim),
                const SizedBox(width: 8),
                Text(t.name, style: Theme.of(context).textTheme.bodySmall!.copyWith(color: AwiColors.ink)),
                const Spacer(),
                Text(t.scope.toUpperCase(), style: Theme.of(context).textTheme.labelSmall!.copyWith(color: t.scope == 'act' ? AwiColors.warning : AwiColors.inkFaint)),
              ]),
            )),
            const SizedBox(height: AwiSpacing.md),
            const SectionHeader(title: 'Recent activity'),
            ...emp.activity.map((a) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(a.time.hour.toString().padLeft(2, '0') + ':' + a.time.minute.toString().padLeft(2, '0'),
                    style: Theme.of(context).textTheme.labelSmall),
                const SizedBox(width: 8),
                Expanded(child: Text(a.text, style: Theme.of(context).textTheme.bodySmall)),
              ]),
            )),
          ]),
        ),
      ),
    );
  }
}
