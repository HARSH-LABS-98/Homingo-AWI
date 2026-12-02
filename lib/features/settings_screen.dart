import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme.dart';
import '../widgets/glass.dart';

/// Settings are frontend-phase local state. In phase 2 these persist to the
/// organisation profile via the backend contract.
final proactiveMonitoringProvider = StateProvider<bool>((ref) => true);
final approvalDefaultsProvider = StateProvider<bool>((ref) => true);
final dailyDigestProvider = StateProvider<bool>((ref) => false);

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView(
      padding: const EdgeInsets.all(AwiSpacing.xl),
      children: [
        Text('Settings', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: AwiSpacing.lg),
        Entrance(index: 0, child: GlassCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SectionHeader(title: 'Workforce'),
            _SwitchTile(
              title: 'Proactive monitoring',
              subtitle: 'Employees watch feeds and raise cases without being asked',
              value: ref.watch(proactiveMonitoringProvider),
              onChanged: (v) => ref.read(proactiveMonitoringProvider.notifier).state = v,
            ),
            _SwitchTile(
              title: 'Approvals required by default',
              subtitle: 'Consequential actions pause for a human decision (recommended)',
              value: ref.watch(approvalDefaultsProvider),
              onChanged: (v) => ref.read(approvalDefaultsProvider.notifier).state = v,
            ),
            _SwitchTile(
              title: 'Daily operations digest',
              subtitle: 'One summary notification each morning at 06:00',
              value: ref.watch(dailyDigestProvider),
              onChanged: (v) => ref.read(dailyDigestProvider.notifier).state = v,
            ),
          ]),
        )),
        const SizedBox(height: AwiSpacing.md),
        Entrance(index: 1, child: GlassCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SectionHeader(title: 'Organisation'),
            Text('Meridian Auto Components (sample)', style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: AwiColors.ink)),
            const SizedBox(height: AwiSpacing.sm),
            Text('First industry: automotive manufacturing & suppliers. Financial transactions and ERP replacement are out of scope for the MVP.',
                style: Theme.of(context).textTheme.bodySmall),
          ]),
        )),
        const SizedBox(height: AwiSpacing.md),
        Entrance(index: 2, child: GlassCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SectionHeader(title: 'Data'),
            Text('All data shown in this build is clearly labelled sample data. Live provider credentials are never stored in the app.',
                style: Theme.of(context).textTheme.bodySmall),
          ]),
        )),
      ],
    );
  }
}

class _SwitchTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _SwitchTile({required this.title, required this.subtitle, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) => Row(children: [
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: AwiColors.ink)),
      Text(subtitle, style: Theme.of(context).textTheme.labelSmall),
    ])),
    // Color comes from the app theme (colorScheme.primary = mist); no removed params used.
    Switch(value: value, onChanged: onChanged),
  ]);
}
