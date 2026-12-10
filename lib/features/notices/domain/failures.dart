/// What can go wrong when talking to the notices API, in terms the UI can
/// act on. The data layer turns every Dio or parsing error into one of
/// these, so no raw error text ever reaches the screen.
sealed class Failure implements Exception {
  const Failure();
}

/// No connection, or the request timed out. Worth retrying.
final class NetworkFailure extends Failure {
  const NetworkFailure();

  @override
  String toString() => 'NetworkFailure()';
}

/// The server answered with an error status.
final class ServerFailure extends Failure {
  const ServerFailure(this.statusCode);

  /// Null only if the server answered without a status code.
  final int? statusCode;

  @override
  String toString() => 'ServerFailure($statusCode)';
}

/// Anything else, such as data the app can't read.
final class UnknownFailure extends Failure {
  const UnknownFailure();

  @override
  String toString() => 'UnknownFailure()';
}
