class AuthTokens {
  const new({required this.accessToken, required this.refreshToken});

  final String accessToken;
  final String refreshToken;

  /// Null if either token is missing.
  static AuthTokens? fromJson(Map<String, Object?> json) {
    final access = json['accessToken'];
    final refresh = json['refreshToken'];
    if (access is! String || refresh is! String) return null;
    return AuthTokens(accessToken: access, refreshToken: refresh);
  }
}
