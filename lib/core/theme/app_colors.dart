import 'package:material_ui/material_ui.dart';

/// Brand palette from the brief (Design direction → Suggested palette).
///
/// Only the theme files read these. Widgets use `colorScheme` or
/// `context.appColors`, never these constants directly.
abstract final class AppPalette {
  static const primary = Color(0xFF0891B2);
  static const primaryContainer = Color(0xFFE6F6FA);
  static const ink = Color(0xFF0F2530);
  static const danger = Color(0xFFE5484D);

  /// Amber used for the snackbar's RETRY in the wireframe. It is not one of
  /// the four palette colours, so it is documented in README → Key decisions.
  static const amber = Color(0xFFF5A524);
}

/// Semantic colours that `ColorScheme` has no slot for.
///
/// Read them with `context.appColors.newLabel`.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.newLabel,
    required this.danger,
    required this.dangerContainer,
    required this.skeleton,
    required this.snackbarBackground,
    required this.snackbarForeground,
    required this.snackbarAction,
  });

  static const light = AppColors(
    newLabel: AppPalette.primary,
    danger: AppPalette.danger,
    // The error-state circle is the danger colour at low opacity.
    dangerContainer: Color(0x1FE5484D),
    skeleton: Color(0xFFDDE3EA),
    snackbarBackground: AppPalette.ink,
    snackbarForeground: Colors.white,
    snackbarAction: AppPalette.amber,
  );

  static const dark = AppColors(
    // The brand teal is too dark on a dark surface, so use a lighter tint.
    newLabel: Color(0xFF5CC8E2),
    danger: Color(0xFFFF6B6F),
    dangerContainer: Color(0x33E5484D),
    skeleton: Color(0xFF2A3A44),
    snackbarBackground: Color(0xFFE3EEF2),
    snackbarForeground: AppPalette.ink,
    // Darker amber so RETRY keeps 5.1:1 contrast on the light snackbar
    // (WCAG AA needs 4.5:1 for normal text).
    snackbarAction: Color(0xFF8F5500),
  );

  /// The "New" label on unread notices.
  final Color newLabel;
  final Color danger;

  /// Background of the error-state circle.
  final Color dangerContainer;

  /// Placeholder bars and squares in the loading skeleton.
  final Color skeleton;
  final Color snackbarBackground;
  final Color snackbarForeground;

  /// The RETRY action on the "Couldn't mark as read" snackbar.
  final Color snackbarAction;

  @override
  AppColors copyWith({
    Color? newLabel,
    Color? danger,
    Color? dangerContainer,
    Color? skeleton,
    Color? snackbarBackground,
    Color? snackbarForeground,
    Color? snackbarAction,
  }) {
    return AppColors(
      newLabel: newLabel ?? this.newLabel,
      danger: danger ?? this.danger,
      dangerContainer: dangerContainer ?? this.dangerContainer,
      skeleton: skeleton ?? this.skeleton,
      snackbarBackground: snackbarBackground ?? this.snackbarBackground,
      snackbarForeground: snackbarForeground ?? this.snackbarForeground,
      snackbarAction: snackbarAction ?? this.snackbarAction,
    );
  }

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    return AppColors(
      newLabel: Color.lerp(newLabel, other.newLabel, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerContainer: Color.lerp(dangerContainer, other.dangerContainer, t)!,
      skeleton: Color.lerp(skeleton, other.skeleton, t)!,
      snackbarBackground: Color.lerp(
        snackbarBackground,
        other.snackbarBackground,
        t,
      )!,
      snackbarForeground: Color.lerp(
        snackbarForeground,
        other.snackbarForeground,
        t,
      )!,
      snackbarAction: Color.lerp(snackbarAction, other.snackbarAction, t)!,
    );
  }
}

extension AppColorsContext on BuildContext {
  /// The semantic colours from the current theme.
  AppColors get appColors => Theme.of(this).extension<AppColors>()!;
}
