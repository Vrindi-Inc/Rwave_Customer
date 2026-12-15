import 'dart:async';

import 'package:customer_app/core/network/api_client.dart';
import 'package:customer_app/core/storage/local_storage.dart';
import 'package:customer_app/core/theme/theme_config.dart';
import 'package:customer_app/core/theme/theme_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final themeRepositoryProvider = Provider<ThemeRepository>(
  (ref) => ThemeRepository(
    ref.watch(dioProvider),
    ref.watch(sharedPreferencesProvider),
  ),
);

final themeConfigProvider = NotifierProvider<ThemeConfigNotifier, ThemeConfig>(
  ThemeConfigNotifier.new,
);

/// Starts with the cached (or default) theme so the first frame
/// is instant, then swaps in the API theme when it arrives.
class ThemeConfigNotifier extends Notifier<ThemeConfig> {
  @override
  ThemeConfig build() {
    final repository = ref.watch(themeRepositoryProvider);
    unawaited(_refresh(repository));
    return repository.loadCached();
  }

  Future<void> _refresh(ThemeRepository repository) async {
    final fresh = await repository.fetchAndCache();
    if (fresh != null && ref.mounted) state = fresh;
  }
}
