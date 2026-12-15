import 'package:customer_app/core/theme/app_theme.dart';
import 'package:customer_app/core/theme/theme_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class App extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(themeConfigProvider);
    return MaterialApp(
      title: 'RestaurantWave',
      theme: AppTheme.build(config, Brightness.light),
      darkTheme: AppTheme.build(config, Brightness.dark),
      home: const Scaffold(body: Center(child: Text('Hello World!'))),
    );
  }
}
