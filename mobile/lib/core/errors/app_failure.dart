enum FailureKind {
  network,
  unauthorized,
  forbidden,
  validation,
  conflict,
  notFound,
  server,
  unknown,
}

class AppFailure implements Exception {
  const AppFailure({
    required this.kind,
    required this.message,
    this.statusCode,
  });

  final FailureKind kind;
  final String message;
  final int? statusCode;

  @override
  String toString() => 'AppFailure($kind, statusCode: $statusCode, message: $message)';
}
