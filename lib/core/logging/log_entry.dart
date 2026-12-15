import 'log_level.dart';

final class LogEntry {
  const LogEntry({
    required this.level,
    required this.message,
    required this.timestamp,
    this.metadata = const <String, Object?>{},
    this.error,
    this.stackTrace,
  });

  final LogLevel level;
  final String message;
  final DateTime timestamp;
  final Map<String, Object?> metadata;
  final Object? error;
  final StackTrace? stackTrace;

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'level': level.name,
      'message': message,
      'timestamp': timestamp.toIso8601String(),
      'metadata': metadata,
      'error': error?.toString(),
      'stackTrace': stackTrace?.toString(),
    };
  }
}
