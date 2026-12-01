import 'package:flutter/material.dart' hide StepState;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme.dart';
import '../core/motion.dart';
import '../data/providers.dart';
import '../data/models.dart';
import '../widgets/glass.dart';
import 'dashboard_screen.dart' show SampleDataBadge;

final caseFilterProvider = StateProvider<CaseStatus?>((ref) => null);

class CasesScreen extends ConsumerWidget {
  const CasesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cases = ref.watch(casesProvider);
    final filter = ref.watch(caseFilterProvider);
    return cases.when(
      loading: () => ListView(padding: const EdgeInsets.all(AwiSpacing.xl), children: [
        for (var i = 0; i < 4; i++) ...[const ShimmerBox(width: double.infinity, height: 110), const SizedBox(height: AwiSpacing.md)],
      ]),
      error: (e, _) => const EmptyState(title: 'Could not load cases', hint: 'Check the connection and retry.'),
      data: (list) {
        final filtered = filter == null ? list : list.where((c) => c.status == filter).toList();
        return RefreshIndicator(
          color: AwiColors.mist,
          onRefresh: () async => ref.invalidate(casesProvider),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AwiSpacing.xl),
            children: [
              Row(children: [
                Expanded(child: Text('Cases', style: Theme.of(context).textTheme.headlineSmall)),
                const SampleDataBadge(),
              ]),
              const SizedBox(height: AwiSpacing.md),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final s in CaseStatus.values)
                  FilterChip(
                    selected: filter == s,
                    onSelected: (_) => ref.read(caseFilterProvider.notifier).state = filter == s ? null : s,
                    label: Text(s.label),
                  ),
                if (filter != null)
                  ActionChip(
                    label: const Text('Clear'),
                    onPressed: () => ref.read(caseFilterProvider.notifier).state = null,
                  ),
              ]),
              const SizedBox(height: AwiSpacing.lg),
              if (filtered.isEmpty)
                const EmptyState(title: 'No cases match this filter', hint: 'Clear the filter to see all cases.'),
              for (final (i, c) in filtered.indexed)
                Entrance(index: i, child: Padding(
                  padding: const EdgeInsets.only(bottom: AwiSpacing.md),
                  child: GlassCard(
                    onTap: () => _openCase(context, c),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(selectedCase.id + '  |  ' + selectedCase.department, style: Theme.of(context).textTheme.labelSmall),
                          const SizedBox(height: 2),
                          Text(c.title, style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: AwiColors.ink)),
                        ])),
                        const SizedBox(width: 8),
                        StatusChip.fromCase(selectedCase.status),
                      ]),
                      if (c.slaNote != null) ...[
                        const SizedBox(height: AwiSpacing.sm),
                        Row(children: [
                          const Icon(Icons.schedule, size: 13, color: AwiColors.critical),
                          const SizedBox(width: 6),
                          Expanded(child: Text(c.slaNote!, style: Theme.of(context).textTheme.labelSmall!.copyWith(color: AwiColors.critical))),
                        ]),
                      ],
                      const SizedBox(height: AwiSpacing.sm),
                      Text(c.steps.where((s) => s.state == StepState.done).length.toString() + '/' + c.steps.length.toString() + ' steps complete',
                          style: Theme.of(context).textTheme.labelSmall),
                    ]),
                  ),
                )),
            ],
          ),
        );
      },
    );
  }

  void _openCase(BuildContext context, WorkCase c) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AwiColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AwiRadii.sheet))),
      builder: (_) => _CaseDetailSheet(caseId: c.id),
    );
  }
}

class _CaseDetailSheet extends ConsumerStatefulWidget {
  final String caseId;
  const _CaseDetailSheet({required this.caseId});

  @override
  ConsumerState<_CaseDetailSheet> createState() => _CaseDetailSheetState();
}

class _CaseDetailSheetState extends ConsumerState<_CaseDetailSheet> {
  bool _busy = false;

  Future<void> _decide(WorkCase c, int stepIndex, bool approve) async {
    if (stepIndex < 0) return;
    setState(() => _busy = true);
    try {
      final updated = await ref.read(awiRepositoryProvider).approveStep(widget.caseId, stepIndex, approve, 'decided in app');
      ref.invalidate(casesProvider);
      ref.invalidate(dashboardProvider);
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text((approve ? 'Approved, case moved to ' : 'Rejected, case marked ') + updated.status.label),
      ));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Action failed: ' + e.toString())));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final availableCases = ref.watch(casesProvider).value ?? const <WorkCase>[];
    WorkCase? c;
    for (final item in availableCases) {
      if (item.id == widget.caseId) { c = item; break; }
    }
    if (c == null) {
      return const Padding(
        padding: EdgeInsets.all(AwiSpacing.xl),
        child: EmptyState(
          title: 'Case unavailable',
          hint: 'It may have been closed or changed.',
        ),
      );
    }

    // Capture the promoted non-null value before using it in button callbacks.
    // Dart cannot promote the mutable nullable local `c` inside closures.
    final selectedCase = c;
    final approvalIndex = selectedCase.steps.indexWhere(
      (step) => step.state == StepState.awaitingApproval,
    );
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.72,
      builder: (context, scroll) => Padding(
        padding: const EdgeInsets.all(AwiSpacing.xl),
        child: ListView(
          controller: scroll,
          children: [
            Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(selectedCase.id + '  |  ' + selectedCase.department, style: Theme.of(context).textTheme.labelSmall),
                const SizedBox(height: 4),
                Text(selectedCase.title, style: Theme.of(context).textTheme.titleLarge),
              ])),
              StatusChip.fromCase(selectedCase.status),
            ]),
            const SizedBox(height: AwiSpacing.lg),
            for (final (i, s) in selectedCase.steps.indexed) _StepTile(step: s, index: i),
            if (selectedCase.status == CaseStatus.needsApproval && approvalIndex != -1) ...[
              const SizedBox(height: AwiSpacing.md),
              Row(children: [
                Expanded(child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AwiColors.mistBright,
                    foregroundColor: AwiColors.bg,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: _busy ? null : () => _decide(selectedCase, approvalIndex, true),
                  icon: const Icon(Icons.check),
                  label: const Text('Approve step'),
                )),
                const SizedBox(width: AwiSpacing.md),
                Expanded(child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AwiColors.critical,
                    side: BorderSide(color: AwiColors.critical.withOpacity(0.5)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: _busy ? null : () => _decide(selectedCase, approvalIndex, false),
                  icon: const Icon(Icons.close),
                  label: const Text('Reject'),
                )),
              ]),
              const SizedBox(height: AwiSpacing.sm),
              Text('Consequential actions require approval by default. This decision is recorded in the case history.',
                  style: Theme.of(context).textTheme.labelSmall),
            ],
          ],
        ),
      ),
    );
  }
}

class _StepTile extends StatelessWidget {
  final CaseStep step;
  final int index;
  const _StepTile({required this.step, required this.index});

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (step.state) {
      StepState.done => (Icons.check_circle, AwiColors.positive),
      StepState.awaitingApproval => (Icons.schedule, AwiColors.warning),
      StepState.running => (Icons.autorenew, AwiColors.mist),
      StepState.pending => (Icons.radio_button_unchecked, AwiColors.inkFaint),
      StepState.failed => (Icons.error_outline, AwiColors.critical),
    };
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Motion.d(context, Motion.base),
      curve: Interval((index / 6).clamp(0.0, 1.0), 1, curve: Motion.easeOut),
      builder: (context, t, child) => Opacity(opacity: t, child: Transform.translate(offset: Offset(0, (1 - t) * 8), child: child)),
      child: Padding(
        padding: const EdgeInsets.only(bottom: AwiSpacing.md),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: AwiSpacing.sm),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(step.label, style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: AwiColors.ink)),
            if (step.detail != null) Text(step.detail!, style: Theme.of(context).textTheme.labelSmall),
          ])),
        ]),
      ),
    );
  }
}
