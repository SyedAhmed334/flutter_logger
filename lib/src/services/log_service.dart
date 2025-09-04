import 'dart:developer' as dev;
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';

import '../models/log_models.dart';

class HiveLoggerConfig {
  final bool enableConsoleOutput;
  final bool enableDevLogging;
  final String logBoxName;
  final int? maxLogEntries;

  const HiveLoggerConfig({
    this.enableConsoleOutput = true,
    this.enableDevLogging = true,
    this.logBoxName = 'app_logs',
    this.maxLogEntries,
  });
}

class HiveLogger {
  static HiveLogger? _instance;
  static HiveLoggerConfig _config = const HiveLoggerConfig();
  
  factory HiveLogger([HiveLoggerConfig? config]) {
    if (config != null) {
      _config = config;
    }
    return _instance ??= HiveLogger._internal();
  }
  
  HiveLogger._internal();

  final List<LogEntry> _logs = [];
  Box<LogEntry>? _logBox;
  bool _isInitialized = false;

  bool get isInitialized => _isInitialized;
  List<LogEntry> get logs => List.unmodifiable(_logs);

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      if (!Hive.isAdapterRegistered(0)) {
        Hive.registerAdapter(LogEntryAdapter());
      }
      if (!Hive.isAdapterRegistered(1)) {
        Hive.registerAdapter(LogLevelAdapter());
      }

      _logBox = await Hive.openBox<LogEntry>(_config.logBoxName);

      _logs.clear();
      _logs.addAll(_logBox!.values.toList());

      if (_config.maxLogEntries != null && _logs.length > _config.maxLogEntries!) {
        await _trimLogs();
      }

      _isInitialized = true;
      
      if (_config.enableDevLogging) {
        info('HiveLogger initialized with ${_logs.length} existing logs');
      }
    } catch (e) {
      if (_config.enableDevLogging) {
        dev.log('Error initializing HiveLogger: $e', name: 'HiveLogger');
      }
      rethrow;
    }
  }

  Future<void> _trimLogs() async {
    if (_config.maxLogEntries == null) return;

    try {
      _logs.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      
      if (_logs.length > _config.maxLogEntries!) {
        final logsToDelete = _logs.sublist(_config.maxLogEntries!);
        
        for (final log in logsToDelete) {
          await log.delete();
        }
        
        _logs.removeRange(_config.maxLogEntries!, _logs.length);
      }
    } catch (e) {
      if (_config.enableDevLogging) {
        dev.log('Error trimming logs: $e', name: 'HiveLogger');
      }
    }
  }

  void log(String message, {LogLevel level = LogLevel.info}) async {
    if (!_isInitialized) {
      throw StateError('HiveLogger not initialized. Call initialize() first.');
    }

    if (_config.enableDevLogging) {
      dev.log(message, name: 'HiveLogger - ${level.name.toUpperCase()}');
    }

    final entry = LogEntry(
      message: message,
      timestamp: DateTime.now(),
      level: level,
    );

    _logs.add(entry);

    await _saveToHive(entry);

    if (_config.maxLogEntries != null && _logs.length > _config.maxLogEntries!) {
      await _trimLogs();
    }

    if (_config.enableConsoleOutput && kDebugMode) {
      print('${entry.timestamp.toIso8601String()} [${level.name.toUpperCase()}] $message');
    }
  }

  Future<void> _saveToHive(LogEntry entry) async {
    try {
      if (_logBox != null) {
        await _logBox!.add(entry);
      }
    } catch (e) {
      if (_config.enableDevLogging) {
        dev.log('Error saving log to Hive: $e', name: 'HiveLogger');
      }
    }
  }

  Future<void> clearLogs() async {
    if (!_isInitialized) {
      throw StateError('HiveLogger not initialized. Call initialize() first.');
    }

    _logs.clear();
    try {
      if (_logBox != null) {
        await _logBox!.clear();
      }
    } catch (e) {
      if (_config.enableDevLogging) {
        dev.log('Error clearing logs from Hive: $e', name: 'HiveLogger');
      }
      rethrow;
    }
  }

  Future<List<LogEntry>> getAllLogs() async {
    if (!_isInitialized) {
      throw StateError('HiveLogger not initialized. Call initialize() first.');
    }

    try {
      if (_logBox != null) {
        return _logBox!.values.toList();
      }
    } catch (e) {
      if (_config.enableDevLogging) {
        dev.log('Error getting logs from Hive: $e', name: 'HiveLogger');
      }
    }
    return [];
  }

  Future<List<LogEntry>> getLogsByLevel(LogLevel level) async {
    final allLogs = await getAllLogs();
    return allLogs.where((log) => log.level == level).toList();
  }

  Future<List<LogEntry>> getLogsByDateRange(DateTime start, DateTime end) async {
    final allLogs = await getAllLogs();
    return allLogs.where((log) => 
      log.timestamp.isAfter(start) && log.timestamp.isBefore(end)
    ).toList();
  }

  Future<String> exportLogsToFile({String? customPath, String? filePrefix}) async {
    if (!_isInitialized) {
      throw StateError('HiveLogger not initialized. Call initialize() first.');
    }

    try {
      final allLogs = await getAllLogs();

      final buffer = StringBuffer();
      buffer.writeln('=== APP LOGS ===');
      buffer.writeln('Generated: ${DateTime.now().toIso8601String()}');
      buffer.writeln('Total entries: ${allLogs.length}');
      buffer.writeln('');

      allLogs.sort((a, b) => a.timestamp.compareTo(b.timestamp));

      for (var logEntry in allLogs) {
        buffer.writeln('${logEntry.timestamp.toIso8601String()} [${logEntry.level.name.toUpperCase()}] ${logEntry.message}');
      }

      buffer.writeln('');
      buffer.writeln('=== END LOGS ===');

      final String filePath;
      if (customPath != null) {
        filePath = customPath;
      } else {
        final tempDir = await getTemporaryDirectory();
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        final prefix = filePrefix ?? 'app_logs';
        filePath = '${tempDir.path}/${prefix}_$timestamp.log';
      }

      final logFile = File(filePath);
      await logFile.writeAsString(buffer.toString());

      if (_config.enableDevLogging) {
        dev.log('Log file created: $filePath', name: 'HiveLogger');
      }
      
      return filePath;
    } catch (e) {
      if (_config.enableDevLogging) {
        dev.log('Error creating log file: $e', name: 'HiveLogger');
      }
      rethrow;
    }
  }

  Future<String> exportLogsToJson({String? customPath, String? filePrefix}) async {
    if (!_isInitialized) {
      throw StateError('HiveLogger not initialized. Call initialize() first.');
    }

    try {
      final allLogs = await getAllLogs();
      allLogs.sort((a, b) => a.timestamp.compareTo(b.timestamp));

      final jsonData = {
        'metadata': {
          'generated': DateTime.now().toIso8601String(),
          'totalEntries': allLogs.length,
        },
        'logs': allLogs.map((log) => log.toJson()).toList(),
      };

      final String filePath;
      if (customPath != null) {
        filePath = customPath;
      } else {
        final tempDir = await getTemporaryDirectory();
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        final prefix = filePrefix ?? 'app_logs';
        filePath = '${tempDir.path}/${prefix}_$timestamp.json';
      }

      final logFile = File(filePath);
      await logFile.writeAsString(jsonData.toString());

      if (_config.enableDevLogging) {
        dev.log('JSON log file created: $filePath', name: 'HiveLogger');
      }
      
      return filePath;
    } catch (e) {
      if (_config.enableDevLogging) {
        dev.log('Error creating JSON log file: $e', name: 'HiveLogger');
      }
      rethrow;
    }
  }

  Future<void> dispose() async {
    try {
      if (_logBox != null) {
        await _logBox!.close();
      }
      _isInitialized = false;
    } catch (e) {
      if (_config.enableDevLogging) {
        dev.log('Error disposing HiveLogger: $e', name: 'HiveLogger');
      }
    }
  }
}

extension HiveLoggerExtension on HiveLogger {
  void debug(String message) => log(message, level: LogLevel.debug);
  void info(String message) => log(message, level: LogLevel.info);
  void warning(String message) => log(message, level: LogLevel.warning);
  void error(String message) => log(message, level: LogLevel.error);
  void critical(String message) => log(message, level: LogLevel.critical);
}

// Global convenience functions
final _logger = HiveLogger();

void logDebug(String message) => _logger.debug(message);
void logInfo(String message) => _logger.info(message);
void logWarning(String message) => _logger.warning(message);
void logError(String message) => _logger.error(message);
void logCritical(String message) => _logger.critical(message);