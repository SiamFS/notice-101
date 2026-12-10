import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

/// Spacing scale shared by every widget, so no widget hard-codes padding.
///
/// Read it with `context.spacing.md`.
@immutable
class AppSpacing extends ThemeExtension<AppSpacing> {
  const AppSpacing({
    required this.xs,
    required this.sm,
    required this.md,
    required this.lg,
    required this.xl,
    required this.xxl,
    required this.radius,
    required this.tile,
    required this.illustration,
  });

  /// The one scale used in both light and dark themes.
  static const regular = AppSpacing(
    xs: 4,
    sm: 8,
    md: 12,
    lg: 16,
    xl: 24,
    xxl: 32,
    radius: 12,
    tile: 40,
    illustration: 72,
  );

  final double xs;
  final double sm;
  final double md;
  final double lg;
  final double xl;
  final double xxl;

  /// Corner radius for cards, icon tiles and the snackbar.
  final double radius;

  /// Side of the square category icon on a card, and of its skeleton.
  final double tile;

  /// Diameter of the circle above the empty, error and caught-up messages.
  final double illustration;

  @override
  AppSpacing copyWith({
    double? xs,
    double? sm,
    double? md,
    double? lg,
    double? xl,
    double? xxl,
    double? radius,
    double? tile,
    double? illustration,
  }) {
    return AppSpacing(
      xs: xs ?? this.xs,
      sm: sm ?? this.sm,
      md: md ?? this.md,
      lg: lg ?? this.lg,
      xl: xl ?? this.xl,
      xxl: xxl ?? this.xxl,
      radius: radius ?? this.radius,
      tile: tile ?? this.tile,
      illustration: illustration ?? this.illustration,
    );
  }

  @override
  AppSpacing lerp(AppSpacing? other, double t) {
    if (other == null) return this;
    return AppSpacing(
      xs: lerpDouble(xs, other.xs, t)!,
      sm: lerpDouble(sm, other.sm, t)!,
      md: lerpDouble(md, other.md, t)!,
      lg: lerpDouble(lg, other.lg, t)!,
      xl: lerpDouble(xl, other.xl, t)!,
      xxl: lerpDouble(xxl, other.xxl, t)!,
      radius: lerpDouble(radius, other.radius, t)!,
      tile: lerpDouble(tile, other.tile, t)!,
      illustration: lerpDouble(illustration, other.illustration, t)!,
    );
  }
}

extension AppSpacingContext on BuildContext {
  /// The spacing scale from the current theme.
  AppSpacing get spacing => Theme.of(this).extension<AppSpacing>()!;
}
