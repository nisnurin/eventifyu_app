/// A user-facing business-rule error (already worded for the end user).
/// Services throw this; the UI shows `message` in a snackbar.
class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}
