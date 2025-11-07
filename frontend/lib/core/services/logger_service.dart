import 'package:get/get.dart';
import 'package:flutter/foundation.dart';

enum LogLevel { debug, info, warn, error }

class LoggerService extends GetxService {
  LogLevel minimumLevel = kDebugMode ? LogLevel.debug : LogLevel.info;

  void log(
    String message, {
    LogLevel level = LogLevel.info,
    String? tag,
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (level.index < minimumLevel.index) return;
    final prefix = _levelPrefix(level);
    final full =
        StringBuffer()
          ..write(prefix)
          ..write(tag != null ? '[$tag] ' : '')
          ..write(message);
    if (error != null) {
      full.write(' | error: $error');
    }
    if (stackTrace != null && kDebugMode) {
      full.write('\n$stackTrace');
    }
    // Using debugPrint for controlled output length
    debugPrint(full.toString());
  }

  String _levelPrefix(LogLevel level) {
    switch (level) {
      case LogLevel.debug:
        return '🐞 DEBUG: ';
      case LogLevel.info:
        return 'ℹ️ INFO: ';
      case LogLevel.warn:
        return '⚠️ WARN: ';
      case LogLevel.error:
        return '❌ ERROR: ';
    }
  }

  void d(String msg, {String? tag}) =>
      log(msg, level: LogLevel.debug, tag: tag);
  void i(String msg, {String? tag}) => log(msg, level: LogLevel.info, tag: tag);
  void w(String msg, {String? tag}) => log(msg, level: LogLevel.warn, tag: tag);
  void e(String msg, {String? tag, Object? error, StackTrace? stackTrace}) =>
      log(
        msg,
        level: LogLevel.error,
        tag: tag,
        error: error,
        stackTrace: stackTrace,
      );
}
