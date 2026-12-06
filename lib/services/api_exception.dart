class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode, this.retryAfterSeconds});
  final String message;
  final int? statusCode;
  final int? retryAfterSeconds;

  @override
  String toString() => message;
}
