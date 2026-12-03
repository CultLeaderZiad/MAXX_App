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
  final base = colors == MaxxColors.light
      ? ThemeData.light()
      : ThemeData.dark();
  return base.copyWith(
    scaffoldBackgroundColor: colors.bgPrimary,
    colorScheme: ColorScheme.fromSeed(
      seedColor: colors.gold,
      brightness: colors == MaxxColors.light
          ? Brightness.light
          : Brightness.dark,
    ),
    textTheme: base.textTheme.apply(
      fontFamily: 'Inter',
      bodyColor: colors.textPrimary,
      displayColor: colors.textPrimary,
    ),
    extensions: [MaxxTheme(colors)],
  );
}

extension MaxxBuildContext on BuildContext {
  MaxxColors get maxx => Theme.of(this).extension<MaxxTheme>()!.colors;
}
