import 'package:customer_app/core/session/session.dart';
import 'package:customer_app/modules/authentication/models/otp_challenge.dart';
import 'package:customer_app/modules/authentication/screens/otp_screen.dart';
import 'package:customer_app/modules/authentication/screens/phone_login_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// All app routes. It lives in app_shell (not core) because it
/// has to know every module's screens.
final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    redirect: (context, state) {
      final status = ref.read(sessionProvider);
      final onLogin = state.matchedLocation.startsWith('/login');
      if (status == SessionStatus.signedOut) return onLogin ? null : '/login';
      return onLogin ? '/' : null;
    },
    routes: [
      GoRoute(path: '/', builder: (context, state) => const _HomePlaceholder()),
      GoRoute(
        path: '/login',
        builder: (context, state) => const PhoneLoginScreen(),
        routes: [
          GoRoute(
            path: 'otp',
            redirect: (context, state) =>
                state.extra is OtpChallenge ? null : '/login',
            builder: (context, state) =>
                OtpScreen(challenge: state.extra! as OtpChallenge),
          ),
        ],
      ),
    ],
  );
  ref
    ..listen(sessionProvider, (_, _) => router.refresh())
    ..onDispose(router.dispose);
  return router;
});

/// Temporary until Home (2a) is built.
class _HomePlaceholder extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(sessionProvider);
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Home: ${status.name}'),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: ref.read(sessionProvider.notifier).signOut,
              child: const Text('Sign out'),
            ),
          ],
        ),
      ),
    );
  }
}
