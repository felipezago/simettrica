import 'package:logger/logger.dart';

class LoggerService {
  static final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 2,
      errorMethodCount: 8,
      lineLength: 120,
      colors: true,
      printEmojis: true,
      dateTimeFormat: DateTimeFormat.dateAndTime,
    ),
  );

  static void debug(String message, {String? tag}) {
    _logger.d(_format(message, tag));
  }

  static void info(String message, {String? tag}) {
    _logger.i(_format(message, tag));
  }

  static void warning(String message, {String? tag}) {
    _logger.w(_format(message, tag));
  }

  static void error(String message,
      {Object? error, StackTrace? stackTrace, String? tag}) {
    _logger.e(_format(message, tag), error: error, stackTrace: stackTrace);
  }

  static String _format(String message, String? tag) {
    return tag != null ? "[$tag] $message" : message;
  }
}
