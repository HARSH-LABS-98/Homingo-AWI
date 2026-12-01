import 'package:flutter/material.dart';

/// Design tokens from docs/DESIGN.md. No ad-hoc colors anywhere else in the app.
class AwiColors {
  static const bg = Color(0xFF0C0F14);
  static const surface = Color(0xFF141922);
  static const surfaceHi = Color(0xFF1B2230);
  static const glassFill = Color(0x0DFFFFFF); // white 5%
  static const hairline = Color(0x14FFFFFF); // white 8%
  static const glassBorder = Color(0x1AFFFFFF); // white 10%
  static const mist = Color(0xFF7FA3C4);
  static const mistBright = Color(0xFFA8C6E0);
  static const mistDim = Color(0xFF4E6A85);
  static const ink = Color(0xFFEEF2F6);
  static const inkSoft = Color(0xFF98A4B3);
  static const inkFaint = Color(0xFF5D6B7C);
  static const critical = Color(0xFFC05B5B);
  static const warning = Color(0xFFC9973F);
  static const positive = Color(0xFF6FA98C);
}

class AwiSpacing {
  static const xs = 4.0, sm = 8.0, md = 16.0, lg = 20.0, xl = 24.0, xxl = 32.0;
}

class AwiRadii {
  static const control = 8.0, card = 14.0, sheet = 20.0;
}

class AwiTheme {
  static ThemeData build() {
    final scheme = ColorScheme.dark(
      primary: AwiColors.mist,
      onPrimary: AwiColors.bg,
      secondary: AwiColors.mistBright,
      surface: AwiColors.surface,
      onSurface: AwiColors.ink,
      error: AwiColors.critical,
      outline: AwiColors.hairline,
    );
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AwiColors.bg,
      fontFamily: 'Inter',
    );
    return base.copyWith(
      textTheme: base.textTheme.apply(bodyColor: AwiColors.ink, displayColor: AwiColors.ink).copyWith(
        headlineSmall: base.textTheme.headlineSmall!.copyWith(fontSize: 30, fontWeight: FontWeight.w600, height: 1.2),
        titleLarge: base.textTheme.titleLarge!.copyWith(fontSize: 20, fontWeight: FontWeight.w600, height: 1.2),
        bodyMedium: base.textTheme.bodyMedium!.copyWith(fontSize: 15, height: 1.5, color: AwiColors.inkSoft),
        bodySmall: base.textTheme.bodySmall!.copyWith(fontSize: 13, height: 1.5, color: AwiColors.inkSoft),
        labelSmall: base.textTheme.labelSmall!.copyWith(fontSize: 11, letterSpacing: 0.8, color: AwiColors.inkFaint),
      ),
      cardTheme: CardThemeData(
        color: AwiColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AwiRadii.card),
          side: const BorderSide(color: AwiColors.hairline),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AwiColors.surface,
        indicatorColor: AwiColors.mist.withOpacity(0.16),
        labelTextStyle: WidgetStatePropertyAll(base.textTheme.labelSmall!.copyWith(color: AwiColors.inkSoft)),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: AwiColors.bg,
        indicatorColor: AwiColors.mist.withOpacity(0.16),
        selectedIconTheme: const IconThemeData(color: AwiColors.mistBright),
        selectedLabelTextStyle: base.textTheme.labelSmall!.copyWith(color: AwiColors.mistBright),
        unselectedLabelTextStyle: base.textTheme.labelSmall!.copyWith(color: AwiColors.inkFaint),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: AwiColors.glassFill,
        side: const BorderSide(color: AwiColors.hairline),
        labelStyle: base.textTheme.labelSmall,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AwiRadii.control)),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: AwiColors.surfaceHi,
        contentTextStyle: TextStyle(color: AwiColors.ink, fontSize: 13),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(AwiRadii.control))),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AwiColors.glassFill,
        hintStyle: base.textTheme.bodySmall!.copyWith(color: AwiColors.inkFaint),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AwiRadii.control),
          borderSide: const BorderSide(color: AwiColors.hairline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AwiRadii.control),
          borderSide: const BorderSide(color: AwiColors.mist),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AwiColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AwiRadii.sheet)),
      ),
    );
  }
}
