import 'package:customer_app/core/theme/app_colors.dart';
import 'package:customer_app/core/theme/theme_config.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('ThemeConfig.fromJson', () {
    test('reads every colour the API sends', () {
      final config = ThemeConfig.fromJson({
        'primary': '#112233',
        'primaryGradient': ['#112233', '#445566'],
        'secondary': '#778899',
        'secondaryGradient': ['#778899', '#AABBCC', '#DDEEFF'],
      });
      expect(config.primary, const Color(0xFF112233));
      expect(config.secondaryGradient, hasLength(3));
    });

    test('uses the defaults when the API sends nothing', () {
      final config = ThemeConfig.fromJson({});
      expect(config.primary, AppColors.primary);
      expect(config.primaryGradient, AppColors.primaryGradient);
      expect(config.secondary, AppColors.secondary);
    });

    test('builds the gradient from a new primary', () {
      final config = ThemeConfig.fromJson({
        'primary': '#112233',
        'primaryGradient': ['not a colour'],
      });
      expect(config.primaryGradient.first, const Color(0xFF112233));
      expect(config.primaryGradient, hasLength(2));
    });

    test('survives a cache round trip', () {
      final json = ThemeConfig.fallback.toJson();
      final config = ThemeConfig.fromJson(json);
      expect(config.primaryGradient, AppColors.primaryGradient);
    });
  });
}
