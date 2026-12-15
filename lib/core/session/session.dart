import 'package:customer_app/core/storage/local_storage.dart';
import 'package:customer_app/core/storage/token_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum SessionStatus { signedOut, guest, signedIn }

/// Status read from the device in main(), before the first frame,
/// so a signed-in customer never sees the login screen flash.
final initialSessionProvider = Provider<SessionStatus>(
  (ref) => throw UnimplementedError('Override in main()'),
);

final sessionProvider = NotifierProvider<SessionNotifier, SessionStatus>(
  SessionNotifier.new,
);

/// Who is using the app. The router watches it: signing in,
/// continuing as guest or signing out moves the customer to the
/// right screen automatically.
class SessionNotifier extends Notifier<SessionStatus> {
  static const _guestKey = 'is_guest';

  @override
  SessionStatus build() => ref.watch(initialSessionProvider);

  Future<void> signIn({
    required String accessToken,
    required String refreshToken,
  }) async {
    await ref
        .read(tokenStorageProvider)
        .save(accessToken: accessToken, refreshToken: refreshToken);
    await ref.read(sharedPreferencesProvider).remove(_guestKey);
    state = SessionStatus.signedIn;
  }

  Future<void> continueAsGuest() async {
    await ref.read(sharedPreferencesProvider).setBool(_guestKey, true);
    state = SessionStatus.guest;
  }

  Future<void> signOut() async {
    await ref.read(tokenStorageProvider).clear();
    await ref.read(sharedPreferencesProvider).remove(_guestKey);
    state = SessionStatus.signedOut;
  }

  /// Used by main() to work out the starting status.
  static Future<SessionStatus> load(
    TokenStorage tokens,
    bool Function(String key) readFlag,
  ) async {
    if (await tokens.readAccessToken() != null) return SessionStatus.signedIn;
    if (readFlag(_guestKey)) return SessionStatus.guest;
    return SessionStatus.signedOut;
  }
}
