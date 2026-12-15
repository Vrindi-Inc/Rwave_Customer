import 'package:customer_app/core/errors/api_error.dart';
import 'package:customer_app/core/errors/app_exception.dart';
import 'package:customer_app/core/network/api_client.dart';
import 'package:customer_app/modules/authentication/models/auth_tokens.dart';
import 'package:customer_app/modules/authentication/models/otp_challenge.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Phone + OTP login calls. Every failure becomes an
/// [AppException] with a message the screen can show as is.
class AuthRepository {
  const new(this._dio);

  static const _defaultResend = Duration(seconds: 30);

  final Dio _dio;

  /// `POST /auth/otp/send` `{ "phone": "+919876543210" }`
  /// returns `{ "resendAfterSeconds": 30 }`.
  Future<OtpChallenge> sendOtp(String phone) async {
    try {
      final response = await _dio.post<Object?>(
        '/auth/otp/send',
        data: {'phone': phone},
      );
      final data = response.data;
      final seconds = data is Map<String, Object?>
          ? data['resendAfterSeconds']
          : null;
      return OtpChallenge(
        phone: phone,
        resendAfter: seconds is int
            ? Duration(seconds: seconds)
            : _defaultResend,
      );
    } on DioException catch (error) {
      throw apiError(error);
    }
  }

  /// `POST /auth/otp/verify` `{ "phone": "...", "code": "123456" }`
  /// returns `{ "accessToken": "...", "refreshToken": "..." }`.
  Future<AuthTokens> verifyOtp({
    required String phone,
    required String code,
  }) async {
    try {
      final response = await _dio.post<Object?>(
        '/auth/otp/verify',
        data: {'phone': phone, 'code': code},
      );
      final data = response.data;
      final tokens = data is Map<String, Object?>
          ? AuthTokens.fromJson(data)
          : null;
      if (tokens == null) {
        throw const AppException('Something went wrong. Please try again.');
      }
      return tokens;
    } on DioException catch (error) {
      throw apiError(error);
    }
  }
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(dioProvider)),
);
