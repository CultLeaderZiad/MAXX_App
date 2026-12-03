import 'package:material_ui/material_ui.dart';

/// Palette ported from `frontend/src/constants/theme.ts`.
@immutable
class MaxxColors {
  const MaxxColors({
    required this.bgPrimary,
    required this.bgSurface,
    required this.bgElevated,
    required this.bgInput,
    required this.gold,
    required this.goldDim,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.border,
    required this.borderActive,
    required this.green,
    required this.red,
    required this.orange,
    required this.blue,
    required this.selectedBorder,
    required this.goldGradient,
  });

  final Color bgPrimary;
  final Color bgSurface;
  final Color bgElevated;
  final Color bgInput;
  final Color gold;
  final Color goldDim;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color border;
  final Color borderActive;
  final Color green;
  final Color red;
  final Color orange;
  final Color blue;
  final Color selectedBorder;
  final List<Color> goldGradient;

  static const dark = MaxxColors(
    bgPrimary: Color(0xFF0A0A0A),
    bgSurface: Color(0xFF111111),
    bgElevated: Color(0xFF1A1A1A),
    bgInput: Color(0xFF161616),
    gold: Color(0xFFC8A96E),
    goldDim: Color(0xFF8A7240),
    textPrimary: Color(0xFFFFFFFF),
    textSecondary: Color(0xFF9A9A9A),
    textMuted: Color(0xFF444444),
    border: Color(0xFF2A2A2A),
    borderActive: Color(0xFFC8A96E),
    green: Color(0xFF2ECC71),
    red: Color(0xFFE74C3C),
    orange: Color(0xFFE67E22),
    blue: Color(0xFF4A90D9),
    selectedBorder: Color(0x45C8A96E),
    goldGradient: [
      Color(0xFF8A6420),
      Color(0xFFC8A96E),
      Color(0xFFF0D090),
    ],
  );

  static const light = MaxxColors(
    bgPrimary: Color(0xFFF5F5F5),
    bgSurface: Color(0xFFFFFFFF),
    bgElevated: Color(0xFFF0F0F0),
    bgInput: Color(0xFFEBEBEB),
    gold: Color(0xFFB8860B),
    goldDim: Color(0xFF8A7240),
    textPrimary: Color(0xFF0A0A0A),
    textSecondary: Color(0xFF555555),
    textMuted: Color(0xFF999999),
    border: Color(0xFFDDDDDD),
    borderActive: Color(0xFFB8860B),
    green: Color(0xFF2ECC71),
    red: Color(0xFFE74C3C),
    orange: Color(0xFFE67E22),
    blue: Color(0xFF4A90D9),
    selectedBorder: Color(0x45B8860B),
    goldGradient: [
      Color(0xFF8A6420),
      Color(0xFFB8860B),
      Color(0xFFD4A843),
    ],
  );
}

abstract final class MaxxSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
  static const xxl = 48.0;
}

abstract final class MaxxRadius {
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 14.0;
  static const xl = 24.0;
  static const pill = 9999.0;
}

/// Power-level titles from `getLevelTitle` in the Expo theme module.
String powerLevelTitle(num power) {
  if (power >= 1000) return 'Sigma';
  if (power >= 800) return 'Sigma in Progress';
  if (power >= 600) return 'Alpha Rising';
  if (power >= 400) return 'Iron Will';
  if (power >= 200) return 'Rising Alpha';
  return 'Beginner';
}
