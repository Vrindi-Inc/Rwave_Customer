import 'package:customer_app/app.dart';
import 'package:customer_app/core/errors/app_exception.dart';
import 'package:customer_app/core/session/session.dart';
import 'package:customer_app/core/storage/local_storage.dart';
import 'package:customer_app/core/storage/token_storage.dart';
import 'package:customer_app/modules/authentication/models/auth_tokens.dart';
import 'package:customer_app/modules/authentication/models/otp_challenge.dart';
import 'package:customer_app/modules/authentication/repositories/auth_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAuthRepository implements AuthRepository {
  String? sentTo;

  @override
  Future<OtpChallenge> sendOtp(String phone) async {
    sentTo = phone;
    return OtpChallenge(phone: phone, resendAfter: const Duration(seconds: 3));
  }

  @override
  Future<AuthTokens> verifyOtp({
    required String phone,
    required String code,
  }) async {
    if (code != '123456') {
      throw const AppException('That code is not right.');
    }
    return const AuthTokens(accessToken: 'a', refreshToken: 'r');
  }
}

class _FakeTokenStorage implements TokenStorage {
  String? access;

  @override
  Future<String?> readAccessToken() async => access;

  @override
  Future<String?> readRefreshToken() async => null;

  @override
  Future<void> save({
    required String accessToken,
    required String refreshToken,
  }) async => access = accessToken;

  @override
  Future<void> clear() async => access = null;
}

void main() {
  testWidgets('phone, wrong code, right code, then home', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final auth = _FakeAuthRepository();
    final tokens = _FakeTokenStorage();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          initialSessionProvider.overrideWithValue(SessionStatus.signedOut),
          authRepositoryProvider.overrideWithValue(auth),
          tokenStorageProvider.overrideWithValue(tokens),
        ],
        child: const App(),
      ),
    );
    await tester.pumpAndSettle();

    // 1b: button disabled until the number is valid.
    expect(find.text('Enter your phone number'), findsOneWidget);
    final sendButton = find.widgetWithText(FilledButton, 'Send code');
    expect(tester.widget<FilledButton>(sendButton).onPressed, isNull);

    await tester.enterText(find.byType(TextField), '9876543210');
    await tester.pump();
    expect(tester.widget<FilledButton>(sendButton).onPressed, isNotNull);

    await tester.tap(sendButton);
    await tester.pumpAndSettle();
    expect(auth.sentTo, '+16097994634');

    // 1c: wrong code shows an inline error and keeps the digits.
    expect(find.text('Enter the code'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '111111');
    await tester.pumpAndSettle();
    expect(find.text('That code is not right.'), findsOneWidget);
    expect(find.text('1'), findsNWidgets(6));

    // Countdown turns into "Resend code".
    expect(find.text('Resend code in 0:03'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('Resend code'), findsOneWidget);

    // Right code signs in and the router opens Home.
    await tester.enterText(find.byType(TextField), '123456');
    await tester.pumpAndSettle();
    expect(find.text('Home: signedIn'), findsOneWidget);
    expect(tokens.access, 'a');
  });

  testWidgets('continue as guest opens home', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          initialSessionProvider.overrideWithValue(SessionStatus.signedOut),
          authRepositoryProvider.overrideWithValue(_FakeAuthRepository()),
          tokenStorageProvider.overrideWithValue(_FakeTokenStorage()),
        ],
        child: const App(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue as guest'));
    await tester.pumpAndSettle();
    expect(find.text('Home: guest'), findsOneWidget);
    expect(prefs.getBool('is_guest'), isTrue);
  });
}
