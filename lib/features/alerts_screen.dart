import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme.dart';
import '../data/providers.dart';
import '../widgets/glass.dart';
import 'dashboard_screen.dart' show SampleDataBadge;

class AlertsScreen extends ConsumerWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alerts = ref.watch(alertsProvider);
    return alerts.when(
      loading: () => ListView(padding: const EdgeInsets.all(AwiSpacing.xl), children: [
        for (var i = 0; i < 4; i++) ...[const ShimmerBox(width: double.infinity, height: 90), const SizedBox(height: AwiSpacing.md)],
      ]),
      error: (e, _) => const EmptyState(title: 'Could not load alerts', hint: 'Check the connection and retry.'),
      data: (list) => RefreshIndicator(
        color: AwiColors.mist,
        onRefresh: () async => ref.invalidate(alertsProvider),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AwiSpacing.xl),
          children: [
            Row(children: [
              Expanded(child: Text('Alerts', style: Theme.of(context).textTheme.headlineSmall)),
              const SampleDataBadge(),
            ]),
            const SizedBox(height: AwiSpacing.lg),
            if (list.isEmpty) const EmptyState(title: 'No alerts', hint: 'Employees will raise alerts here when they detect issues.'),
            for (final (i, a) in list.indexed)
              Entrance(index: i, child: Opacity(
                opacity: a.acknowledged ? 0.55 : 1,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: AwiSpacing.md),
                  child: GlassCard(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Expanded(child: Text(a.title, style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: AwiColors.ink))),
                        StatusChip.fromSeverity(a.severity),
                      ]),
                      const SizedBox(height: 6),
                      Text(a.detail, style: Theme.of(context).textTheme.bodySmall),
                      const SizedBox(height: AwiSpacing.sm),
                      Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                        TextButton(
                          onPressed: a.acknowledged ? null : () async {
                            try {
                              await ref.read(awiRepositoryProvider).acknowledgeAlert(a.id);
                              ref.invalidate(alertsProvider);
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Alert acknowledged')));
                            } catch (e) {
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: ' + e.toString())));
                            }
                          },
                          child: Text(a.acknowledged ? 'Acknowledged' : 'Acknowledge'),
                        ),
                      ]),
                    ]),
                  ),
                ),
              )),
          ],
        ),
      ),
    );
  }
}
