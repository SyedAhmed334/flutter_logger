# Flutter Hive Logger

A comprehensive logging package for Flutter applications with Hive-based persistence, multiple log levels, and flexible export options.

## Features

- ✅ **Persistent Logging**: Logs are stored locally using Hive database
- ✅ **Multiple Log Levels**: Debug, Info, Warning, Error, Critical
- ✅ **Singleton Pattern**: Easy to use across your entire app
- ✅ **Configurable**: Customize console output, dev logging, and storage options
- ✅ **Export Options**: Export logs to text files or JSON format
- ✅ **Memory Management**: Optional log trimming to prevent unlimited storage growth
- ✅ **Performance**: Efficient storage and retrieval with Hive
- ✅ **Filter & Query**: Get logs by level or date range

## Installation

Add this to your `pubspec.yaml`:

```yaml
dependencies:
  flutter_hive_logger: ^1.0.0
```

Then run:
```bash
flutter pub get
```

## Quick Start

### 1. Initialize the Logger

```dart
import 'package:flutter_hive_logger/flutter_hive_logger.dart';
import 'package:hive_flutter/hive_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive
  await Hive.initFlutter();
  
  // Initialize the logger
  await HiveLogger().initialize();
  
  runApp(MyApp());
}
```

### 2. Basic Logging

```dart
import 'package:flutter_hive_logger/flutter_hive_logger.dart';

// Using the logger instance
final logger = HiveLogger();

// Log different levels
logger.debug('This is a debug message');
logger.info('User logged in successfully');
logger.warning('Low disk space detected');
logger.error('Failed to connect to server');
logger.critical('Database corruption detected');

// Or use global convenience functions
logInfo('This is an info message');
logError('This is an error message');
```

## Configuration

You can customize the logger behavior by passing a configuration:

```dart
final config = HiveLoggerConfig(
  enableConsoleOutput: true,      // Show logs in console (debug mode)
  enableDevLogging: true,         // Enable developer logging
  logBoxName: 'my_app_logs',     // Custom Hive box name
  maxLogEntries: 1000,           // Limit stored log entries (optional)
);

final logger = HiveLogger(config);
await logger.initialize();
```

## Advanced Usage

### Export Logs

```dart
// Export to text file
final textFilePath = await logger.exportLogsToFile();
print('Logs exported to: $textFilePath');

// Export to JSON
final jsonFilePath = await logger.exportLogsToJson();
print('JSON logs exported to: $jsonFilePath');

// Export with custom path and prefix
final customPath = await logger.exportLogsToFile(
  customPath: '/custom/path/logs.txt',
  filePrefix: 'my_app',
);
```

### Filtering Logs

```dart
// Get all logs
final allLogs = await logger.getAllLogs();

// Get logs by level
final errorLogs = await logger.getLogsByLevel(LogLevel.error);

// Get logs by date range
final yesterday = DateTime.now().subtract(Duration(days: 1));
final today = DateTime.now();
final recentLogs = await logger.getLogsByDateRange(yesterday, today);
```

### Clear Logs

```dart
// Clear all stored logs
await logger.clearLogs();
```

### Proper Disposal

```dart
@override
void dispose() async {
  await HiveLogger().dispose();
  super.dispose();
}
```

## Configuration Options

| Option | Type | Default | Description |
|--------|------|---------|-------------|
| `enableConsoleOutput` | `bool` | `true` | Show logs in console during debug mode |
| `enableDevLogging` | `bool` | `true` | Enable internal developer logging |
| `logBoxName` | `String` | `'app_logs'` | Name of the Hive box for storage |
| `maxLogEntries` | `int?` | `null` | Maximum number of log entries to keep (null = unlimited) |

## Log Levels

| Level | Description | Use Case |
|-------|-------------|----------|
| `debug` | Detailed information for debugging | Development debugging |
| `info` | General information messages | App flow, user actions |
| `warning` | Warning messages that don't stop execution | Potential issues, deprecated usage |
| `error` | Error messages for handled exceptions | Recoverable errors |
| `critical` | Critical errors that may crash the app | Unrecoverable errors |

## Best Practices

### 1. Initialize Early
Always initialize the logger in your `main()` function before using it:

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await HiveLogger().initialize();
  runApp(MyApp());
}
```

### 2. Use Appropriate Log Levels
```dart
// ✅ Good
logger.debug('Processing user data: ${user.id}');
logger.info('User ${user.name} logged in');
logger.warning('API response time exceeded threshold');
logger.error('Failed to save user preferences: $error');
logger.critical('Database connection lost');

// ❌ Avoid
logger.error('User clicked button'); // Use info instead
logger.debug('Critical system failure'); // Use critical instead
```

### 3. Memory Management
For long-running apps, consider setting `maxLogEntries`:

```dart
final config = HiveLoggerConfig(
  maxLogEntries: 5000, // Keep only last 5000 entries
);
```

### 4. Error Handling
Always wrap logger operations in try-catch when needed:

```dart
try {
  await someDatabaseOperation();
  logger.info('Database operation completed');
} catch (e) {
  logger.error('Database operation failed: $e');
  rethrow;
}
```

## Example App

See the `/example` directory for a complete Flutter app demonstrating all features of the logger.

## Performance Considerations

- **Initialization**: Call `initialize()` once at app startup
- **Memory**: Use `maxLogEntries` for long-running apps
- **File I/O**: Export operations are async and don't block the UI
- **Storage**: Hive provides efficient binary storage

## Troubleshooting

### Common Issues

**Issue**: `StateError: HiveLogger not initialized`
```dart
// Solution: Always initialize first
await HiveLogger().initialize();
```

**Issue**: Logs not persisting
```dart
// Solution: Ensure Hive is initialized before logger
await Hive.initFlutter();
await HiveLogger().initialize();
```

**Issue**: Too many stored logs
```dart
// Solution: Set maxLogEntries or clear logs periodically
final config = HiveLoggerConfig(maxLogEntries: 1000);
// Or clear manually
await HiveLogger().clearLogs();
```

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is licensed under the MIT License - see the LICENSE file for details.