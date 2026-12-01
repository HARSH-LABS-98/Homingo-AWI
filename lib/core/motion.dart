import 'package:flutter/material.dart';

/// Central motion system. Reduced-motion honoured app-wide: when
/// MediaQuery.disableAnimations is true, durations collapse to ~1ms.
class Motion {
  static const fast = Duration(milliseconds: 150);
  static const base = Duration(milliseconds: 250);
  static const slow = Duration(milliseconds: 400);
  static const stagger = Duration(milliseconds: 60);

  static const easeOut = Cubic(0.215, 0.61, 0.355, 1.0); // easeOutCubic
  static const easeInOut = Curves.easeInOutCubicEmphasized;

  static Duration d(BuildContext context, [Duration? duration]) =>
      MediaQuery.of(context).disableAnimations ? const Duration(milliseconds: 1) : (duration ?? base);

  /// Fade + subtle rise, used by page transitions and entrance reveals.
  static Widget fadeSlide(Animation<double> anim, Widget child, {double offset = 12}) {
    final t = CurvedAnimation(parent: anim, curve: easeOut);
    return FadeTransition(
      opacity: t,
      child: AnimatedBuilder(
        animation: t,
        builder: (context, _) => Transform.translate(
          offset: Offset(0, (1 - t.value) * offset),
          child: child,
        ),
      ),
    );
  }
}
