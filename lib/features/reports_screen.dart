import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme.dart';
import '../core/motion.dart';
import '../data/providers.dart';
import '../widgets/glass.dart';
import 'dashboard_screen.dart' show SampleDataBadge;

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final report = ref.watch(reportProvider);
    return RefreshIndicator(
      color: AwiColors.mist,
      onRefresh: () async => ref.invalidate(reportProvider),
      child: report.when(
        loading: () => ListView(padding: const EdgeInsets.all(AwiSpacing.xl), children: [
          for (var i = 0; i < 5; i++) ...[const ShimmerBox(width: double.infinity, height: 60), const SizedBox(height: AwiSpacing.md)],
        ]),
        error: (e, _) => const EmptyState(title: 'Could not load report', hint: 'Pull to refresh once the service is reachable.'),
        data: (r) => ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AwiSpacing.xl),
          children: [
            Row(children: [
              Expanded(child: Text(r.title, style: Theme.of(context).textTheme.headlineSmall!.copyWith(fontSize: 24))),
              const SampleDataBadge(),
            ]),
            const SizedBox(height: AwiSpacing.md),
            Entrance(index: 0, child: GlassCard(
              child: Text(r.summary, style: Theme.of(context).textTheme.bodyMedium),
            )),
            const SizedBox(height: AwiSpacing.lg),
            for (final (i, m) in r.metrics.indexed)
              Entrance(index: i + 1, child: Padding(
                padding: const EdgeInsets.only(bottom: AwiSpacing.md),
                child: GlassCard(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Expanded(child: Text(m.label, style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: AwiColors.ink))),
                      Text(m.display, style: Theme.of(context).textTheme.labelSmall),
                    ]),
                    const SizedBox(height: AwiSpacing.sm),
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: m.value),
                      duration: Motion.d(context, Motion.slow),
                      curve: Motion.easeOut,
                      builder: (context, v, _) => ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: v,
                          minHeight: 8,
                          backgroundColor: AwiColors.surfaceHi,
                          color: AwiColors.mist,
                        ),
                      ),
                    ),
                  ]),
                ),
              )),
          ],
        ),
      ),
    );
  }
}
