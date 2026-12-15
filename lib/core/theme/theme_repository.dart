import 'dart:convert';

import 'package:customer_app/core/theme/theme_config.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeRepository {
  const new(this._dio, this._prefs);

  static const _cacheKey = 'theme_config';
  static const _endpoint = '/app/theme';

  final Dio _dio;
  final SharedPreferences _prefs;

  /// Last theme the API sent, or the default if there is none.
  ThemeConfig loadCached() {
    final raw = _prefs.getString(_cacheKey);
    if (raw == null) return ThemeConfig.fallback;
    try {
      final json = jsonDecode(raw);
      if (json is Map<String, Object?>) return ThemeConfig.fromJson(json);
    } on FormatException {
      // Corrupt cache: ignore it and use the default.
    }
    return ThemeConfig.fallback;
  }

  /// Fetches the theme and caches it. Returns null if the API
  /// fails, so the current theme stays on screen.
  Future<ThemeConfig?> fetchAndCache() async {
    try {
      final response = await _dio.get<Object?>(_endpoint);
      final data = response.data;
      if (data is! Map<String, Object?>) return null;
      final config = ThemeConfig.fromJson(data);
      await _prefs.setString(_cacheKey, jsonEncode(config.toJson()));
      return config;
    } on DioException {
      return null;
    }
  }
}
