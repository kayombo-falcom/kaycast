/// A readable error shown to the user.
class Failure implements Exception {
  const Failure(this.message);

  final String message;

  @override
  String toString() => message;
}
