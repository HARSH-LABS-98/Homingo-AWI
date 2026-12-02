import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/theme.dart';
import '../data/providers.dart';
import '../widgets/glass.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dash = ref.watch(dashboardProvider);
    return RefreshIndicator(
      color: AwiColors.mist,
      onRefresh: () async {
        ref.invalidate(dashboardProvider);
      },
      child: dash.when(
        loading: () => const _DashboardSkeleton(),
        error: (e, _) => const EmptyState(title: 'Could not load dashboard', hint: 'Pull to refresh — if this persists, the data service is unreachable.'),
        data: (d) => ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AwiSpacing.xl),
          children: [
            Row(children: [
              Expanded(child: Text('Operations overview', style: Theme.of(context).textTheme.headlineSmall)),
              const SampleDataBadge(),
              IconButton(
                tooltip: 'Refresh',
                onPressed: () => ref.invalidate(dashboardProvider),
                icon: const Icon(Icons.refresh, color: AwiColors.inkSoft),
              ),
            ]),
            const SizedBox(height: AwiSpacing.md),
            LayoutBuilder(builder: (context, c) {
              final cols = c.maxWidth > 1000 ? 4 : 2;
              return Entrance(index: 0, child: GridView.count(
                crossAxisCount: cols,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: AwiSpacing.md,
                crossAxisSpacing: AwiSpacing.md,
                childAspectRatio: c.maxWidth > 1000 ? 3.2 : 2.6,
                children: [
                  StatTile(value: d.openCases, label: 'Open cases', onTap: () => context.go('/cases')),
                  StatTile(value: d.pendingApprovals, label: 'Pending approvals', accent: AwiColors.warning, onTap: () => context.go('/cases')),
                  StatTile(value: d.slaRisks, label: 'SLA risks', accent: AwiColors.critical, onTap: () => context.go('/cases')),
                  StatTile(value: d.employeesOnline, label: 'Employees online', accent: AwiColors.positive, onTap: () => context.go('/employees')),
                ],
              ));
            }),
            const SizedBox(height: AwiSpacing.xl),
            Entrance(index: 1, child: Column(children: [
              const SectionHeader(title: 'Active cases', trailing: 'tap to open'),
              for (final c in d.latestCases)
                Padding(
                  padding: const EdgeInsets.only(bottom: AwiSpacing.sm),
                  child: GlassCard(
                    onTap: () => context.go('/cases'),
                    padding: const EdgeInsets.all(AwiSpacing.md),
                    child: Row(children: [
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(c.id, style: Theme.of(context).textTheme.labelSmall),
                        const SizedBox(height: 2),
                        Text(c.title, style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: AwiColors.ink)),
                        if (c.slaNote != null) ...[
                          const SizedBox(height: 4),
                          Text(c.slaNote!, style: Theme.of(context).textTheme.labelSmall!.copyWith(color: AwiColors.critical)),
                        ],
                      ])),
                      const SizedBox(width: 8),
                      StatusChip.fromCase(c.status),
                    ]),
                  ),
                ),
            ])),
            Entrance(index: 2, child: Column(children: [
              const SectionHeader(title: 'Latest alerts'),
              for (final a in d.latestAlerts)
                Padding(
                  padding: const EdgeInsets.only(bottom: AwiSpacing.sm),
                  child: GlassCard(
                    onTap: () => context.go('/alerts'),
                    padding: const EdgeInsets.all(AwiSpacing.md),
                    child: Row(children: [
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(a.title, style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: AwiColors.ink)),
                        Text(a.detail, style: Theme.of(context).textTheme.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                      ])),
                      const SizedBox(width: 8),
                      StatusChip.fromSeverity(a.severity),
                    ]),
                  ),
                ),
            ])),
          ],
        ),
      ),
    );
  }
}

class SampleDataBadge extends StatelessWidget {
  const SampleDataBadge({super.key});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: AwiColors.tint(AwiColors.mist, 0.10),
      borderRadius: BorderRadius.circular(AwiRadii.control),
      border: Border.all(color: AwiColors.mistDim),
    ),
    child: Text('SAMPLE DATA', style: Theme.of(context).textTheme.labelSmall!.copyWith(color: AwiColors.mist, letterSpacing: 1)),
  );
}

class _DashboardSkeleton extends StatelessWidget {
  const _DashboardSkeleton();
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(AwiSpacing.xl),
    children: [
      const ShimmerBox(width: 240, height: 30),
      const SizedBox(height: AwiSpacing.xl),
      for (var i = 0; i < 4; i++) ...[
        const ShimmerBox(width: double.infinity, height: 84),
        const SizedBox(height: AwiSpacing.md),
      ],
    ],
  );
}
