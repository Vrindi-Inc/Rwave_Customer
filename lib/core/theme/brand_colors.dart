import 'package:material_ui/material_ui.dart';

/// Brand colours that Material's ColorScheme has no slot for,
/// such as gradients. Screens read them via `context.colors`.
class BrandColors extends ThemeExtension<BrandColors> {
  const new({required this.primaryGradient, required this.secondaryGradient});

  final LinearGradient primaryGradient;
  final LinearGradient secondaryGradient;

  @override
  BrandColors copyWith({
    LinearGradient? primaryGradient,
    LinearGradient? secondaryGradient,
  }) {
    return BrandColors(
      primaryGradient: primaryGradient ?? this.primaryGradient,
      secondaryGradient: secondaryGradient ?? this.secondaryGradient,
    );
  }

  /// Blends smoothly when the API theme replaces the cached one.
  @override
  BrandColors lerp(BrandColors? other, double t) {
    if (other == null) return this;
    return BrandColors(
      primaryGradient: LinearGradient.lerp(
        primaryGradient,
        other.primaryGradient,
        t,
      )!,
      secondaryGradient: LinearGradient.lerp(
        secondaryGradient,
        other.secondaryGradient,
        t,
      )!,
    );
  }
}
