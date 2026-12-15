import 'dart:convert';
import 'dart:io';

import 'log_entry.dart';
import 'log_level.dart';

abstract interface class LoggerService {
  Future<void> log(
    LogLevel level,
    String message, {
    Map<String, Object?> metadata,
    Object? error,
    StackTrace? stackTrace,
  });
}

abstract interface class LogStore {
  Future<void> append(LogEntry entry);
}

final class MemoryLogStore implements LogStore {
  final List<LogEntry> entries = <LogEntry>[];

  @override
  Future<void> append(LogEntry entry) async {
    entries.add(entry);
  }
}

final class FileLogStore implements LogStore {
  const FileLogStore(this.file);

  final File file;

  @override
  Future<void> append(LogEntry entry) async {
    await file.parent.create(recursive: true);
    await file.writeAsString(
      '${jsonEncode(entry.toJson())}\n',
      mode: FileMode.append,
      flush: true,
    );
  }
}

final class AppLogger implements LoggerService {
  const AppLogger({required this.store, this.clock});

  final LogStore store;
  final DateTime Function()? clock;

  Future<void> trace(
    String message, {
    Map<String, Object?> metadata = const <String, Object?>{},
  }) {
    return log(LogLevel.trace, message, metadata: metadata);
  }

  Future<void> debug(
    String message, {
    Map<String, Object?> metadata = const <String, Object?>{},
  }) {
    return log(LogLevel.debug, message, metadata: metadata);
  }

  Future<void> info(
    String message, {
    Map<String, Object?> metadata = const <String, Object?>{},
  }) {
    return log(LogLevel.info, message, metadata: metadata);
  }

  Future<void> warning(
    String message, {
    Map<String, Object?> metadata = const <String, Object?>{},
  }) {
    return log(LogLevel.warning, message, metadata: metadata);
  }

  Future<void> error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    Map<String, Object?> metadata = const <String, Object?>{},
  }) {
    return log(
      LogLevel.error,
      message,
      metadata: metadata,
      error: error,
      stackTrace: stackTrace,
    );
  }

  @override
  Future<void> log(
    LogLevel level,
    String message, {
    Map<String, Object?> metadata = const <String, Object?>{},
    Object? error,
    StackTrace? stackTrace,
  }) async {
    await store.append(
      LogEntry(
        level: level,
        message: message,
        timestamp: (clock ?? DateTime.now)().toUtc(),
        metadata: Map<String, Object?>.unmodifiable(metadata),
        error: error,
        stackTrace: stackTrace,
      ),
    );
  }
}

final class CrashLogger {
  const CrashLogger({required this.logger});

  final LoggerService logger;

  Future<void> record(Object error, StackTrace stackTrace) {
    return logger.log(
      LogLevel.error,
      'Unhandled application error',
      error: error,
      stackTrace: stackTrace,
    );
  }
}
