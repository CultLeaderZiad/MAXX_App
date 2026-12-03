import 'package:material_ui/material_ui.dart';

/// Ember-on-ink brand tokens. Every hex in the app lives here.
///
/// Dark canvas is ink, not pure black. Ember is the brand primary.
/// Steel is the secondary. Pine is success. The muted text is light
/// enough to read on ink (the old #444444 on #0A0A0A was not).
abstract final class MaxxPalette {
  static const ember = Color(0xFFF0B429);
  static const emberDeep = Color(0xFF5C3B0E);
  static const emberSoft = Color(0xFFFFE1A8);
  static const onEmber = Color(0xFF1C1406);

  static const ink = Color(0xFF12161C);
  static const inkDeep = Color(0xFF0C1016);
  static const inkRaised = Color(0xFF1E2430);
  static const inkHigh = Color(0xFF282F3C);
  static const inkInput = Color(0xFF333C4B);
  static const bone = Color(0xFFF4F0E6);
  static const mist = Color(0xFFC9D0D8);
  static const ash = Color(0xFF8E98A6);
  static const line = Color(0xFF3C4656);

  static const steel = Color(0xFF8FB4C9);
  static const onSteel = Color(0xFF0E1C24);
  static const steelDeep = Color(0xFF243640);
  static const steelSoft = Color(0xFFD5E6EF);

  static const pine = Color(0xFF7DCEA0);
  static const onPine = Color(0xFF052117);
  static const pineDeep = Color(0xFF1E4D34);
  static const pineSoft = Color(0xFFC8F5DC);

  static const clay = Color(0xFFFFB4AB);
  static const onClay = Color(0xFF690005);
  static const clayDeep = Color(0xFF5C1A16);
  static const claySoft = Color(0xFFFFDAD6);

  static const warning = Color(0xFFE39A45);

  static const paper = Color(0xFFFBF7F1);
  static const paperRaised = Color(0xFFF3EEE6);
  static const paperHigh = Color(0xFFE8E2D6);
  static const paperInput = Color(0xFFDDD6C8);
  static const cocoa = Color(0xFF1C1B19);
  static const cocoaSoft = Color(0xFF4E463C);
  static const paperLine = Color(0xFFD4CBBE);
  static const paperOutline = Color(0xFF7E766C);

  static const emberInk = Color(0xFF8A4B08);
  static const onEmberInk = Color(0xFFFFFFFF);
  static const emberWash = Color(0xFFFFDDB3);
  static const emberWashInk = Color(0xFF2E1500);

  static const tide = Color(0xFF1F4B5C);
  static const onTide = Color(0xFFFFFFFF);
  static const tideWash = Color(0xFFD3E7F0);
  static const tideInk = Color(0xFF062029);

  static const grove = Color(0xFF1B6B45);
  static const onGrove = Color(0xFFFFFFFF);
  static const groveWash = Color(0xFFC8F5DC);
  static const groveInk = Color(0xFF052117);

  static const brick = Color(0xFFBA1A1A);
  static const onBrick = Color(0xFFFFFFFF);
  static const brickWash = Color(0xFFFFDAD6);
  static const brickInk = Color(0xFF410002);

  static const emberSelected = Color(0x45F0B429);
  static const emberInkSelected = Color(0x458A4B08);
}

/// Screen tokens. Widgets read these. They are the same colors as [scheme].
@immutable
class MaxxColors {
  const MaxxColors({
    required this.scheme,
    required this.bgPrimary,
    required this.bgSurface,
    required this.bgElevated,
    required this.bgInput,
    required this.gold,
    required this.goldDim,
    required this.onBrand,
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

  final ColorScheme scheme;
  final Color bgPrimary;
  final Color bgSurface;
  final Color bgElevated;
  final Color bgInput;
  final Color gold;
  final Color goldDim;
  final Color onBrand;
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

  static final dark = MaxxColors(
    scheme: darkScheme,
    bgPrimary: MaxxPalette.ink,
    bgSurface: MaxxPalette.inkRaised,
    bgElevated: MaxxPalette.inkHigh,
    bgInput: MaxxPalette.inkInput,
    gold: MaxxPalette.ember,
    goldDim: MaxxPalette.emberDeep,
    onBrand: MaxxPalette.onEmber,
    textPrimary: MaxxPalette.bone,
    textSecondary: MaxxPalette.mist,
    textMuted: MaxxPalette.ash,
    border: MaxxPalette.line,
    borderActive: MaxxPalette.ember,
    green: MaxxPalette.pine,
    red: MaxxPalette.clay,
    orange: MaxxPalette.warning,
    blue: MaxxPalette.steel,
    selectedBorder: MaxxPalette.emberSelected,
    goldGradient: const [
      MaxxPalette.emberDeep,
      MaxxPalette.ember,
      MaxxPalette.emberSoft,
    ],
  );

  static final light = MaxxColors(
    scheme: lightScheme,
    bgPrimary: MaxxPalette.paper,
    bgSurface: MaxxPalette.paperRaised,
    bgElevated: MaxxPalette.paperHigh,
    bgInput: MaxxPalette.paperInput,
    gold: MaxxPalette.emberInk,
    goldDim: MaxxPalette.emberWash,
    onBrand: MaxxPalette.onEmberInk,
    textPrimary: MaxxPalette.cocoa,
    textSecondary: MaxxPalette.cocoaSoft,
    textMuted: MaxxPalette.paperOutline,
    border: MaxxPalette.paperLine,
    borderActive: MaxxPalette.emberInk,
    green: MaxxPalette.grove,
    red: MaxxPalette.brick,
    orange: MaxxPalette.warning,
    blue: MaxxPalette.tide,
    selectedBorder: MaxxPalette.emberInkSelected,
    goldGradient: const [
      MaxxPalette.emberWash,
      MaxxPalette.emberInk,
      MaxxPalette.emberDeep,
    ],
  );
}

final ColorScheme darkScheme = ColorScheme.fromSeed(
  seedColor: MaxxPalette.ember,
  brightness: Brightness.dark,
  dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
  primary: MaxxPalette.ember,
  onPrimary: MaxxPalette.onEmber,
  primaryContainer: MaxxPalette.emberDeep,
  onPrimaryContainer: MaxxPalette.emberSoft,
  secondary: MaxxPalette.steel,
  onSecondary: MaxxPalette.onSteel,
  secondaryContainer: MaxxPalette.steelDeep,
  onSecondaryContainer: MaxxPalette.steelSoft,
  tertiary: MaxxPalette.pine,
  onTertiary: MaxxPalette.onPine,
  tertiaryContainer: MaxxPalette.pineDeep,
  onTertiaryContainer: MaxxPalette.pineSoft,
  error: MaxxPalette.clay,
  onError: MaxxPalette.onClay,
  errorContainer: MaxxPalette.clayDeep,
  onErrorContainer: MaxxPalette.claySoft,
  surface: MaxxPalette.ink,
  onSurface: MaxxPalette.bone,
  surfaceDim: MaxxPalette.inkDeep,
  surfaceBright: MaxxPalette.inkInput,
  surfaceContainerLowest: MaxxPalette.inkDeep,
  surfaceContainerLow: MaxxPalette.ink,
  surfaceContainer: MaxxPalette.inkRaised,
  surfaceContainerHigh: MaxxPalette.inkHigh,
  surfaceContainerHighest: MaxxPalette.inkInput,
  onSurfaceVariant: MaxxPalette.mist,
  outline: MaxxPalette.ash,
  outlineVariant: MaxxPalette.line,
  inverseSurface: MaxxPalette.bone,
  onInverseSurface: MaxxPalette.ink,
  inversePrimary: MaxxPalette.emberInk,
  shadow: MaxxPalette.inkDeep,
  scrim: MaxxPalette.inkDeep,
  surfaceTint: MaxxPalette.ember,
);

final ColorScheme lightScheme = ColorScheme.fromSeed(
  seedColor: MaxxPalette.emberInk,
  dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
  primary: MaxxPalette.emberInk,
  onPrimary: MaxxPalette.onEmberInk,
  primaryContainer: MaxxPalette.emberWash,
  onPrimaryContainer: MaxxPalette.emberWashInk,
  secondary: MaxxPalette.tide,
  onSecondary: MaxxPalette.onTide,
  secondaryContainer: MaxxPalette.tideWash,
  onSecondaryContainer: MaxxPalette.tideInk,
  tertiary: MaxxPalette.grove,
  onTertiary: MaxxPalette.onGrove,
  tertiaryContainer: MaxxPalette.groveWash,
  onTertiaryContainer: MaxxPalette.groveInk,
  error: MaxxPalette.brick,
  onError: MaxxPalette.onBrick,
  errorContainer: MaxxPalette.brickWash,
  onErrorContainer: MaxxPalette.brickInk,
  surface: MaxxPalette.paper,
  onSurface: MaxxPalette.cocoa,
  surfaceDim: MaxxPalette.paperInput,
  surfaceBright: MaxxPalette.paper,
  surfaceContainerLowest: MaxxPalette.paper,
  surfaceContainerLow: MaxxPalette.paperRaised,
  surfaceContainer: MaxxPalette.paperRaised,
  surfaceContainerHigh: MaxxPalette.paperHigh,
  surfaceContainerHighest: MaxxPalette.paperInput,
  onSurfaceVariant: MaxxPalette.cocoaSoft,
  outline: MaxxPalette.paperOutline,
  outlineVariant: MaxxPalette.paperLine,
  inverseSurface: MaxxPalette.ink,
  onInverseSurface: MaxxPalette.bone,
  inversePrimary: MaxxPalette.ember,
  shadow: MaxxPalette.inkDeep,
  scrim: MaxxPalette.inkDeep,
  surfaceTint: MaxxPalette.emberInk,
);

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
