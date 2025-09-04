import 'package:hive/hive.dart';

part 'log_models.g.dart';

@HiveType(typeId: 1)
enum LogLevel {
  @HiveField(0)
  debug,
  @HiveField(1)
  info,
  @HiveField(2)
  warning,
  @HiveField(3)
  error,
  @HiveField(4)
  critical,
}

@HiveType(typeId: 0)
class LogEntry extends HiveObject {
  @HiveField(0)
  final String message;

  @HiveField(1)
  final DateTime timestamp;

  @HiveField(2)
  final LogLevel level;

  LogEntry({
    required this.message,
    required this.timestamp,
    required this.level,
  });

  Map<String, dynamic> toJson() {
    return {
      'message': message,
      'timestamp': timestamp.toIso8601String(),
      'level': level.name,
    };
  }

  factory LogEntry.fromJson(Map<String, dynamic> json) {
    return LogEntry(
      message: json['message'],
      timestamp: DateTime.parse(json['timestamp']),
      level: LogLevel.values.firstWhere(
        (e) => e.name == json['level'],
        orElse: () => LogLevel.info,
      ),
    );
  }

  @override
  String toString() {
    return '${timestamp.toIso8601String()} [${level.name.toUpperCase()}] $message';
  }
}