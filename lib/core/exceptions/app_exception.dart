class AppException implements Exception {
  const AppException({
    required this.message,
    this.code,
    this.cause,
    this.stackTrace,
  });

  final String message;
  final String? code;
  final Object? cause;
  final StackTrace? stackTrace;

  @override
  String toString() {
    final codeSuffix = code == null ? '' : ' [$code]';
    return 'AppException$codeSuffix: $message';
  }
}
