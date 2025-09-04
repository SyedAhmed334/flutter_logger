# Flutter Hive Logger Example

This example app demonstrates all the features of the `flutter_hive_logger` package.

## Features Demonstrated

- **Initialization**: How to properly set up the logger
- **Multiple Log Levels**: Buttons to create logs at different levels
- **Real-time Display**: Shows all logged entries in a scrollable list
- **Export Functionality**: Export logs to file
- **Clear Logs**: Remove all stored logs
- **Visual Indicators**: Color-coded log levels with appropriate icons

## Running the Example

1. Make sure you have Flutter installed
2. Navigate to the example directory:
   ```bash
   cd flutter_hive_logger/example
   ```
3. Get dependencies:
   ```bash
   flutter pub get
   ```
4. Run the app:
   ```bash
   flutter run
   ```

## What You'll See

The app includes:

- **Header buttons**: Create logs at different levels (Debug, Info, Warning, Error, Critical)
- **Export button**: In the app bar to export all logs to a file
- **Clear button**: In the app bar to remove all logs
- **Log list**: Displays all logs with timestamps, levels, and color-coded indicators
- **Log counter**: Shows total number of stored logs

## Code Walkthrough

### Initialization
```dart
await Hive.initFlutter();
final config = HiveLoggerConfig(
  enableConsoleOutput: true,
  maxLogEntries: 100,
);
final logger = HiveLogger(config);
await logger.initialize();
```

### Creating Logs
```dart
logger.log('Message', level: LogLevel.info);
// Or use convenience methods
logger.info('Info message');
```

### Displaying Logs
```dart
final logs = await logger.getAllLogs();
// Display in ListView with proper formatting
```

### Exporting Logs
```dart
final filePath = await logger.exportLogsToFile();
```

This example shows the complete lifecycle of using the logger in a real Flutter application.