import 'package:customer_app/core/errors/app_exception.dart';
import 'package:customer_app/core/session/session.dart';
import 'package:customer_app/core/theme/app_palette.dart';
import 'package:customer_app/modules/authentication/models/country_code.dart';
import 'package:customer_app/modules/authentication/repositories/auth_repository.dart';
import 'package:customer_app/modules/authentication/widgets/country_code_button.dart';
import 'package:customer_app/modules/authentication/widgets/legal_links.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// 1b: Login with phone number.
class PhoneLoginScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<PhoneLoginScreen> createState() => _PhoneLoginScreenState();
}

class _PhoneLoginScreenState extends ConsumerState<PhoneLoginScreen> {
  final _phone = TextEditingController();
  CountryCode _country = CountryCode.unitedStates;
  var _sending = false;
  String? _error;

  bool get _isValid => _country.isValid(_phone.text);

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final challenge = await ref
          .read(authRepositoryProvider)
          .sendOtp(_country.e164(_phone.text));
      if (!mounted) return;
      setState(() => _sending = false);
      // push, so "Change" on the OTP screen comes back here with
      // the number still filled in.
      await context.push('/login/otp', extra: challenge);
    } on AppException catch (error) {
      if (mounted) {
        setState(() {
          _sending = false;
          _error = error.message;
        });
      }
    }
  }

  void _onSubmitted(String _) {
    if (_isValid && !_sending) _sendCode().ignore();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Enter your phone number', style: text.headlineSmall),
                  const SizedBox(height: 8),
                  Text(
                    "We'll send you a 6-digit code to log in.",
                    style: text.bodyMedium?.copyWith(
                      color: context.colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 32),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CountryCodeButton(
                        selected: _country,
                        onChanged: (country) => setState(() {
                          _country = country;
                          _error = null;
                        }),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _phone,
                          autofocus: true,
                          keyboardType: TextInputType.phone,
                          autofillHints: const [
                            AutofillHints.telephoneNumberNational,
                          ],
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(_country.digits),
                          ],
                          decoration: InputDecoration(
                            hintText: 'Phone number',
                            errorText: _error,
                            errorMaxLines: 3,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onChanged: (_) => setState(() => _error = null),
                          onSubmitted: _onSubmitted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                    ),
                    onPressed: _isValid && !_sending ? _sendCode : null,
                    child: _sending
                        ? const SizedBox.square(
                            dimension: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Send code'),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: _sending
                        ? null
                        : ref.read(sessionProvider.notifier).continueAsGuest,
                    child: const Text('Continue as guest'),
                  ),
                  const SizedBox(height: 24),
                  const LegalLinks(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
