import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_spacing.dart';

/// Light and dark themes built from the brief's palette.
///
/// `static final`, so each theme is built once, not on every rebuild.
abstract final class AppTheme {
  static final ThemeData light = _build(
    colorScheme: ColorScheme.fromSeed(seedColor: AppPalette.primary).copyWith(
      primary: AppPalette.primary,
      onPrimary: Colors.white,
      primaryContainer: AppPalette.primaryContainer,
      onPrimaryContainer: AppPalette.ink,
      onSurface: AppPalette.ink,
      error: AppPalette.danger,
    ),
    colors: AppColors.light,
  );

  static final ThemeData dark = _build(
    // In dark mode the seed's own tones give readable contrast; only the
    // error colour is pinned to the brief's danger red.
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppPalette.primary,
      brightness: Brightness.dark,
    ).copyWith(error: AppColors.dark.danger),
    colors: AppColors.dark,
  );

  static ThemeData _build({
    required ColorScheme colorScheme,
    required AppColors colors,
  }) {
    const spacing = AppSpacing.regular;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(spacing.radius),
    );

    return ThemeData(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      extensions: [spacing, colors],
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: colorScheme.surface,
        shape: shape.copyWith(
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        showCheckmark: false,
        selectedColor: colorScheme.primary,
        side: BorderSide(color: colorScheme.outline),
        labelStyle: TextStyle(color: colorScheme.onSurface),
        secondaryLabelStyle: TextStyle(color: colorScheme.onPrimary),
        padding: EdgeInsets.symmetric(horizontal: spacing.sm),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: colors.snackbarBackground,
        contentTextStyle: TextStyle(color: colors.snackbarForeground),
        actionTextColor: colors.snackbarAction,
        shape: shape,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(shape: const StadiumBorder()),
      ),
    );
  }
}
