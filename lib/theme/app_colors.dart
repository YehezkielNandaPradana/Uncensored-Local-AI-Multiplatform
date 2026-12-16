import 'package:flutter/material.dart';

extension ThemeExt on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  Color get bg => Theme.of(this).scaffoldBackgroundColor;
  Color get bgSidebar =>
      isDark ? AppColors.darkBgSidebar : AppColors.lightBgSidebar;
  Color get bgPanel => Theme.of(this).colorScheme.surface;
  Color get bgInput => isDark ? AppColors.darkBgInput : AppColors.lightBgInput;
  Color get bgMsgAi => isDark ? AppColors.darkBgMsgAi : AppColors.lightBgMsgAi;
  Color get bgHover => isDark ? AppColors.darkBgHover : AppColors.lightBgHover;
  Color get border => Theme.of(this).dividerColor;
  Color get borderFaint =>
      isDark ? AppColors.darkBorderFaint : AppColors.lightBorderFaint;

  Color get text => isDark ? AppColors.darkText : AppColors.lightText;
  Color get textM => isDark ? AppColors.darkTextM : AppColors.lightTextM;
  Color get textD => isDark ? AppColors.darkTextD : AppColors.lightTextD;

  /// iOS system blue — #007AFF in light mode, #0A84FF in dark mode.
  Color get accent => isDark ? AppColors.accentDark : AppColors.accent;

  /// Translucent fill used by Liquid Glass surfaces.
  Color get glassFill => isDark
      ? Colors.white.withValues(alpha: 0.08)
      : Colors.white.withValues(alpha: 0.62);

  /// Hairline edge that makes glass surfaces read as glass.
  Color get glassBorder => isDark
      ? Colors.white.withValues(alpha: 0.14)
      : Colors.white.withValues(alpha: 0.55);
}

/// Liquid Glass design tokens (MyFinance / iOS style).
///
/// Light: tinted #E6EBF2 backdrop, white glass surfaces, solid #007AFF.
/// Dark: calm iOS charcoal #1C1C1E / #2C2C2E with #0A84FF. Solid colours
/// only — no neon, no rainbow gradients.
class AppColors {
  AppColors._();

  // ── Common Colors ──────────────────────────────────────────────
  static const accent = Color(0xFF007AFF); // iOS blue (light)
  static const accentDark = Color(0xFF0A84FF); // iOS blue (dark)
  static const accentDim = Color(0xFF0062CC);
  static const accentHi = Color(0xFF0A84FF);
  static const green = Color(0xFF34C759); // iOS green
  static const red = Color(0xFFFF3B30); // iOS red
  static const orange = Color(0xFFFF9500); // iOS orange

  // ── Dark Theme Colors (calm iOS dark) ──────────────────────────
  static const darkBg = Color(0xFF1C1C1E);
  static const darkBgSidebar = Color(0xFF1C1C1E);
  static const darkBgPanel = Color(0xFF2C2C2E);
  static const darkBgInput = Color(0xFF2C2C2E);
  static const darkBgMsgAi = Color(0xFF2C2C2E);
  static const darkBgHover = Color(0xFF3A3A3C);
  static const darkBorder = Color(0xFF3A3A3C);
  static const darkBorderFaint = Color(0xFF2A2A2C);
  static const darkText = Color(0xFFFFFFFF);
  static const darkTextM = Color(0xFF98989F);
  static const darkTextD = Color(0xFF636366);

  // ── Light Theme Colors ─────────────────────────────────────────
  static const lightBg = Color(0xFFE6EBF2); // tinted backdrop for glass
  static const lightBgSidebar = Color(0xFFEDF1F7);
  static const lightBgPanel = Color(0xFFFFFFFF);
  static const lightBgInput = Color(0xFFFFFFFF);
  static const lightBgMsgAi = Color(0xFFFFFFFF);
  static const lightBgHover = Color(0xFFDCE6F2);
  static const lightBorder = Color(0xFFC9D4E3);
  static const lightBorderFaint = Color(0xFFDEE6F0);
  static const lightText = Color(0xFF1C1C1E);
  static const lightTextM = Color(0xFF6C6C70);
  static const lightTextD = Color(0xFFAEAEB2);

  // ── Label colours ──────────────────────────────────────────────
  static const uncensored = Color(0xFFFF3B30);
  static const standard = Color(0xFF007AFF);
  static const custom = Color(0xFF34C759);

  // ── Glass ──────────────────────────────────────────────────────
  /// Backdrop blur radius for Liquid Glass surfaces.
  static const glassBlur = 24.0;

  /// Subtle same-family blue sheen for logo tiles (not a rainbow gradient).
  static const accentGradient = LinearGradient(
    colors: [Color(0xFF0A84FF), Color(0xFF007AFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
