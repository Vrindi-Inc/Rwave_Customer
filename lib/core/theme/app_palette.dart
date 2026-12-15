import 'package:customer_app/core/theme/app_colors.dart';
import 'package:customer_app/core/theme/brand_colors.dart';
import 'package:material_ui/material_ui.dart';

/// The one place screens read colours from: `context.colors.primary`.
///
/// Brand colours come from the API (or the defaults), and surface
/// and text colours follow light / dark mode automatically.
class AppPalette {
  const new(this._theme);

  final ThemeData _theme;

  ColorScheme get _scheme => _theme.colorScheme;
  BrandColors get _brand => _theme.extension<BrandColors>()!;

  // Brand: from the API, with defaults.
  Color get primary => _scheme.primary;
  Color get onPrimary => _scheme.onPrimary;
  Color get secondary => _scheme.secondary;
  Color get onSecondary => _scheme.onSecondary;
  LinearGradient get primaryGradient => _brand.primaryGradient;
  LinearGradient get secondaryGradient => _brand.secondaryGradient;

  // Surfaces and text: follow light / dark mode.
  Color get background => _scheme.surface;
  Color get card => _scheme.surfaceContainerLow;
  Color get textPrimary => _scheme.onSurface;
  Color get textSecondary => _scheme.onSurfaceVariant;
  Color get divider => _scheme.outlineVariant;

  // Status.
  Color get error => _scheme.error;
  Color get success => AppColors.success;
  Color get warning => AppColors.warning;
}

extension AppPaletteContext on BuildContext {
  AppPalette get colors => AppPalette(Theme.of(this));
}
