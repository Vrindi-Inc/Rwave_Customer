import 'package:material_ui/material_ui.dart';

/// Built-in brand colours. Used when the API sends nothing,
/// sends an invalid value, or cannot be reached.
abstract final class AppColors {
  static const primary = Color(0xFFE4572E);
  static const primaryGradient = [Color(0xFFE4572E), Color(0xFFF2A541)];

  static const secondary = Color(0xFF2E86AB);
  static const secondaryGradient = [Color(0xFF2E86AB), Color(0xFF1B4965)];

  // Fixed colours: never sent by the API.
  static const success = Color(0xFF2E7D32);
  static const warning = Color(0xFFF9A825);
}
