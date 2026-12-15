import 'package:customer_app/app.dart';
import 'package:customer_app/core/session/session.dart';
import 'package:customer_app/core/storage/local_storage.dart';
import 'package:customer_app/core/storage/token_storage.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final view = WidgetsBinding.instance.platformDispatcher.views.first;
  final shortestSide = view.physicalSize.shortestSide / view.devicePixelRatio;
  if (shortestSide < 600) {
    await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  }

  final prefs = await SharedPreferences.getInstance();
  final session = await SessionNotifier.load(
    const TokenStorage(FlutterSecureStorage()),
    (key) => prefs.getBool(key) ?? false,
  );

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        initialSessionProvider.overrideWithValue(session),
      ],
      child: const App(),
    ),
  );
}
