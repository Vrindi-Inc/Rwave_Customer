/// An error with a message that is safe to show the user.
/// Repositories throw it; screens catch it and show `message`.
class AppException implements Exception {
  const new(this.message);

  final String message;

  @override
  String toString() => message;
}
