import 'package:customer_app/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Theme colours as the API sends them, e.g.
/// ```json
/// {
///   "primary": "#E4572E",
///   "primaryGradient": ["#E4572E", "#F2A541"],
///   "secondary": "#2E86AB",
///   "secondaryGradient": ["#2E86AB", "#1B4965"]
/// }
/// ```
class ThemeConfig {
  const new({
    required this.primary,
    required this.primaryGradient,
    required this.secondary,
    required this.secondaryGradient,
  });

  /// Reads API or cached JSON. Never throws:
  /// - a missing or invalid colour uses the default;
  /// - a missing gradient is made from its base colour, so a
  ///   new brand colour never sits next to the old gradient.
  factory fromJson(Map<String, Object?> json) {
    final primary = _parseHex(json['primary']) ?? AppColors.primary;
    final secondary = _parseHex(json['secondary']) ?? AppColors.secondary;
    return ThemeConfig(
      primary: primary,
      primaryGradient:
          _parseGradient(json['primaryGradient']) ??
          _gradientFrom(primary, AppColors.primary, AppColors.primaryGradient),
      secondary: secondary,
      secondaryGradient:
          _parseGradient(json['secondaryGradient']) ??
          _gradientFrom(
            secondary,
            AppColors.secondary,
            AppColors.secondaryGradient,
          ),
    );
  }

  /// Used before the API has ever answered.
  static const fallback = ThemeConfig(
    primary: AppColors.primary,
    primaryGradient: AppColors.primaryGradient,
    secondary: AppColors.secondary,
    secondaryGradient: AppColors.secondaryGradient,
  );

  final Color primary;
  final List<Color> primaryGradient;
  final Color secondary;
  final List<Color> secondaryGradient;

  Map<String, Object?> toJson() => {
    'primary': _toHex(primary),
    'primaryGradient': primaryGradient.map(_toHex).toList(),
    'secondary': _toHex(secondary),
    'secondaryGradient': secondaryGradient.map(_toHex).toList(),
  };

  /// Accepts `#RRGGBB` or `RRGGBB`. Returns null for anything else.
  static Color? _parseHex(Object? value) {
    if (value is! String) return null;
    final hex = value.trim().replaceFirst('#', '');
    if (hex.length != 6) return null;
    final rgb = int.tryParse(hex, radix: 16);
    return rgb == null ? null : Color(0xFF000000 | rgb);
  }

  /// A list of 2 or more valid colours, otherwise null.
  static List<Color>? _parseGradient(Object? value) {
    if (value is! List<Object?> || value.length < 2) return null;
    final colors = value.map(_parseHex).toList();
    if (colors.contains(null)) return null;
    return colors.cast<Color>();
  }

  /// The default gradient if the colour is the default one,
  /// otherwise the colour fading to a lighter shade of itself.
  static List<Color> _gradientFrom(
    Color color,
    Color defaultColor,
    List<Color> defaultGradient,
  ) {
    if (color == defaultColor) return defaultGradient;
    return [color, Color.lerp(color, Colors.white, 0.35)!];
  }

  static String _toHex(Color color) {
    final rgb = color.toARGB32() & 0xFFFFFF;
    return '#${rgb.toRadixString(16).padLeft(6, '0')}';
  }
}
