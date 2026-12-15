/// A code has been sent to [phone]; the customer may ask for a
/// new one after [resendAfter].
class OtpChallenge {
  const new({required this.phone, required this.resendAfter});

  /// International format, e.g. `+919876543210`.
  final String phone;
  final Duration resendAfter;
}
