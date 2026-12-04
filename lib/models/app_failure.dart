enum FailureKind {
  connection,
  timeout,
  server,
  session,
  validation,
  cancelled,
  unknown,
}

class AppFailure implements Exception {
  const AppFailure(
    this.message, {
    this.kind = FailureKind.unknown,
    this.statusCode,
  });
  final String message;
  final FailureKind kind;
  final int? statusCode;
  @override
  String toString() => message;
}
