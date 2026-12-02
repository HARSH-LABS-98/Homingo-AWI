import 'dart:ui' show FontFeature, ImageFilter;
import 'package:flutter/material.dart';
import '../core/motion.dart';
import '../core/theme.dart';
import '../data/models.dart';

/// Smoky glass surface: blur + hairline border, restrained by design tokens.
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Color? border;

  const GlassCard({super.key, required this.child, this.padding = const EdgeInsets.all(AwiSpacing.lg), this.onTap, this.border});

  @override
  Widget build(BuildContext context) {
    final card = ClipRRect(
      borderRadius: BorderRadius.circular(AwiRadii.card),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          decoration: BoxDecoration(
            color: AwiColors.glassFill,
            borderRadius: BorderRadius.circular(AwiRadii.card),
            border: Border.all(color: border ?? AwiColors.glassBorder),
          ),
          padding: padding,
          child: child,
        ),
      ),
    );
    if (onTap == null) return card;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AwiRadii.card),
        child: card,
      ),
    );
  }
}

class StatusChip extends StatelessWidget {
  final String label;
  final Color color;
  const StatusChip({super.key, required this.label, required this.color});

  static StatusChip fromCase(CaseStatus s) => StatusChip(label: s.label, color: switch (s) {
    CaseStatus.needsApproval => AwiColors.warning,
    CaseStatus.inProgress => AwiColors.mist,
    CaseStatus.blocked => AwiColors.critical,
    CaseStatus.closed => AwiColors.positive,
  });

  static StatusChip fromEmployee(EmployeeStatus s) => StatusChip(label: s.label, color: switch (s) {
    EmployeeStatus.active => AwiColors.positive,
    EmployeeStatus.monitoring => AwiColors.mist,
    EmployeeStatus.idle => AwiColors.inkFaint,
  });

  static StatusChip fromSeverity(Severity s) => StatusChip(label: s.label, color: switch (s) {
    Severity.critical => AwiColors.critical,
    Severity.warning => AwiColors.warning,
    Severity.info => AwiColors.mist,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AwiColors.tint(color, 0.12),
        borderRadius: BorderRadius.circular(AwiRadii.control),
        border: Border.all(color: AwiColors.tint(color, 0.35)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 6, height: 6, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.labelSmall!.copyWith(color: color)),
      ]),
    );
  }
}

/// Animated count-up number tile. Honours reduced motion.
class StatTile extends StatefulWidget {
  final int value;
  final String label;
  final Color? accent;
  final VoidCallback? onTap;
  const StatTile({super.key, required this.value, required this.label, this.accent, this.onTap});

  @override
  State<StatTile> createState() => _StatTileState();
}

class _StatTileState extends State<StatTile> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: Motion.slow);
  late final Animation<double> _a = CurvedAnimation(parent: _c, curve: Motion.easeOut);

  @override
  void initState() {
    super.initState();
    _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shown = MediaQuery.of(context).disableAnimations ? 1.0 : _a.value;
    final value = (widget.value * shown).round();
    return GlassCard(
      onTap: widget.onTap,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        Text(value.toString(),
            style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                  color: widget.accent ?? AwiColors.ink,
                  fontFeatures: const [FontFeature.tabularFigures()],
                )),
        const SizedBox(height: 4),
        Text(widget.label, style: Theme.of(context).textTheme.labelSmall),
      ]),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String? trailing;
  const SectionHeader({super.key, required this.title, this.trailing});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AwiSpacing.sm),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(title, style: Theme.of(context).textTheme.titleLarge),
      if (trailing != null) Text(trailing!, style: Theme.of(context).textTheme.labelSmall),
    ]),
  );
}

class ShimmerBox extends StatefulWidget {
  final double? width, height;
  const ShimmerBox({super.key, this.width, this.height = 16});
  @override
  State<ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<ShimmerBox> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.of(context).disableAnimations) {
      return Container(width: widget.width, height: widget.height, color: AwiColors.surfaceHi);
    }
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) => Container(
        width: widget.width, height: widget.height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(4),
          gradient: LinearGradient(
            begin: Alignment(-1 + 2 * _c.value, 0), end: Alignment(0 + 2 * _c.value, 0),
            colors: [AwiColors.surfaceHi, AwiColors.tint(AwiColors.surfaceHi, 0.5), AwiColors.surfaceHi],
          ),
        ),
      ),
    );
  }
}

/// Staggered entrance wrapper for lists of cards.
class Entrance extends StatefulWidget {
  final int index;
  final Widget child;
  const Entrance({super.key, required this.index, required this.child});
  @override
  State<Entrance> createState() => _EntranceState();
}

class _EntranceState extends State<Entrance> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: Motion.base);

  @override
  void initState() {
    super.initState();
    Future.delayed(Motion.stagger * widget.index.clamp(0, 8).toDouble(), () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Motion.fadeSlide(_c, widget.child);
}

class EmptyState extends StatelessWidget {
  final String title;
  final String hint;
  const EmptyState({super.key, required this.title, required this.hint});

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AwiSpacing.xl),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.inbox_outlined, color: AwiColors.inkFaint, size: 32),
        const SizedBox(height: AwiSpacing.sm),
        Text(title, style: Theme.of(context).textTheme.titleLarge!.copyWith(fontSize: 16)),
        const SizedBox(height: 4),
        Text(hint, style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
      ]),
    ),
  );
}
