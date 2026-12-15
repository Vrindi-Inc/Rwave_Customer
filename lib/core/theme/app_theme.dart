import 'package:customer_app/core/theme/brand_colors.dart';
import 'package:customer_app/core/theme/theme_config.dart';
import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  static ThemeData build(ThemeConfig config, Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: config.primary,
      secondary: config.secondary,
      brightness: brightness,
      // Keeps the generated primary close to the brand colour.
      dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
    );
    return ThemeData(
      colorScheme: scheme,
      extensions: [
        BrandColors(
          primaryGradient: _linear(config.primaryGradient),
          secondaryGradient: _linear(config.secondaryGradient),
        ),
      ],
    );
  }

  static LinearGradient _linear(List<Color> colors) => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: colors,
  );
}
