import 'dart:async';

import 'package:customer_app/core/errors/app_exception.dart';
import 'package:customer_app/core/session/session.dart';
import 'package:customer_app/core/theme/app_palette.dart';
import 'package:customer_app/modules/authentication/models/otp_challenge.dart';
import 'package:customer_app/modules/authentication/repositories/auth_repository.dart';
import 'package:customer_app/modules/authentication/widgets/otp_boxes.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// 1c: Enter the 6-digit code.
class OtpScreen extends ConsumerStatefulWidget {
  const new({required this.challenge, super.key});

  final OtpChallenge challenge;

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final _code = TextEditingController();
  late OtpChallenge _challenge = widget.challenge;
  Timer? _timer;
  var _secondsLeft = 0;
  var _verifying = false;
  var _resending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    super.dispose();
  }

  void _startCountdown() {
    _timer?.cancel();
    _secondsLeft = _challenge.resendAfter.inSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsLeft <= 1) timer.cancel();
      setState(() => _secondsLeft--);
    });
  }

  Future<void> _verify(String code) async {
    if (_verifying) return;
    setState(() {
      _verifying = true;
      _error = null;
    });
    try {
      final tokens = await ref
          .read(authRepositoryProvider)
          .verifyOtp(phone: _challenge.phone, code: code);
      // The router sees the new session and opens Home.
      await ref
          .read(sessionProvider.notifier)
          .signIn(
            accessToken: tokens.accessToken,
            refreshToken: tokens.refreshToken,
          );
    } on AppException catch (error) {
      // Keep the digits on screen: never clear the screen on error.
      if (mounted) {
        setState(() {
          _verifying = false;
          _error = error.message;
        });
      }
    }
  }

  Future<void> _resend() async {
    setState(() {
      _resending = true;
      _error = null;
    });
    try {
      final challenge = await ref
          .read(authRepositoryProvider)
          .sendOtp(_challenge.phone);
      if (!mounted) return;
      _code.clear();
      setState(() {
        _challenge = challenge;
        _resending = false;
        _startCountdown();
      });
    } on AppException catch (error) {
      if (mounted) {
        setState(() {
          _resending = false;
          _error = error.message;
        });
      }
    }
  }

  void _onCompleted(String code) => _verify(code).ignore();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(
      color: context.colors.textSecondary,
    );
    final countdown = '0:${_secondsLeft.toString().padLeft(2, '0')}';

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Enter the code', style: text.headlineSmall),
                  const SizedBox(height: 8),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text('Sent to ${_challenge.phone}', style: muted),
                      TextButton(
                        onPressed: _verifying ? null : context.pop,
                        child: const Text('Change'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  OtpBoxes(
                    controller: _code,
                    enabled: !_verifying,
                    hasError: _error != null,
                    onCompleted: _onCompleted,
                  ),
                  if (_error case final error?) ...[
                    const SizedBox(height: 8),
                    Text(
                      error,
                      style: text.bodySmall?.copyWith(
                        color: context.colors.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  if (_verifying)
                    const Center(child: CircularProgressIndicator())
                  else if (_secondsLeft > 0)
                    Text(
                      'Resend code in $countdown',
                      textAlign: TextAlign.center,
                      style: muted,
                    )
                  else
                    TextButton(
                      onPressed: _resending ? null : _resend,
                      child: const Text('Resend code'),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
