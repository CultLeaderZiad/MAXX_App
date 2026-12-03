import 'package:material_ui/material_ui.dart';
import 'package:maxx/core/theme/maxx_colors.dart';

class MaxxTheme extends ThemeExtension<MaxxTheme> {
  const MaxxTheme(this.colors);

  final MaxxColors colors;

  @override
  MaxxTheme copyWith({MaxxColors? colors}) => MaxxTheme(colors ?? this.colors);

  @override
  MaxxTheme lerp(ThemeExtension<MaxxTheme>? other, double t) {
    if (other is! MaxxTheme) return this;
    return t < 0.5 ? this : other;
  }
}

ThemeData maxxThemeData(MaxxColors colors) {
  final scheme = colors.scheme;
  final base = ThemeData(colorScheme: scheme);
  final text = base.textTheme
      .apply(
        fontFamily: 'Inter',
        bodyColor: scheme.onSurface,
        displayColor: scheme.onSurface,
      )
      .copyWith(
        headlineLarge: base.textTheme.headlineLarge?.copyWith(
          fontFamily: 'Cinzel',
          color: scheme.onSurface,
        ),
        headlineMedium: base.textTheme.headlineMedium?.copyWith(
          fontFamily: 'Cinzel',
          color: scheme.onSurface,
        ),
        titleLarge: base.textTheme.titleLarge?.copyWith(
          fontFamily: 'Cinzel',
          color: scheme.onSurface,
        ),
      );
  return base.copyWith(
    scaffoldBackgroundColor: colors.bgPrimary,
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: FadeUpwardsPageTransitionsBuilder(),
        TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
        TargetPlatform.macOS: FadeUpwardsPageTransitionsBuilder(),
      },
    ),
    canvasColor: colors.bgPrimary,
    textTheme: text,
    primaryTextTheme: text,
    appBarTheme: AppBarTheme(
      backgroundColor: colors.bgPrimary,
      foregroundColor: colors.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: text.titleLarge,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: colors.bgSurface,
      indicatorColor: colors.selectedBorder,
      labelTextStyle: WidgetStatePropertyAll(
        TextStyle(fontFamily: 'Inter', color: colors.textSecondary),
      ),
    ),
    dividerTheme: DividerThemeData(color: colors.border),
    dialogTheme: DialogThemeData(backgroundColor: colors.bgSurface),
    bottomSheetTheme: BottomSheetThemeData(backgroundColor: colors.bgSurface),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: colors.bgElevated,
      contentTextStyle: TextStyle(color: colors.textPrimary),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: colors.gold),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: colors.gold,
      foregroundColor: colors.onBrand,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.bgInput,
      hintStyle: TextStyle(color: colors.textMuted),
      labelStyle: TextStyle(color: colors.textSecondary),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: colors.border),
        borderRadius: BorderRadius.circular(MaxxRadius.md),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: colors.gold),
        borderRadius: BorderRadius.circular(MaxxRadius.md),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return colors.onBrand;
        return colors.textMuted;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return colors.gold;
        return colors.bgInput;
      }),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: colors.gold,
      thumbColor: colors.gold,
      inactiveTrackColor: colors.border,
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return colors.gold;
        return colors.bgInput;
      }),
      checkColor: WidgetStatePropertyAll(colors.onBrand),
    ),
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return colors.gold;
        return colors.textMuted;
      }),
    ),
    listTileTheme: ListTileThemeData(
      iconColor: colors.gold,
      textColor: colors.textPrimary,
    ),
    extensions: [MaxxTheme(colors)],
  );
}

extension MaxxBuildContext on BuildContext {
  MaxxColors get maxx => Theme.of(this).extension<MaxxTheme>()!.colors;

  ColorScheme get maxxScheme => Theme.of(this).colorScheme;
}
