import 'package:flutter/material.dart';
import 'package:flutter_hive_logger/flutter_hive_logger.dart';
import 'package:hive_flutter/hive_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive
  await Hive.initFlutter();
  
  // Initialize the logger with custom config
  const config = HiveLoggerConfig(
    enableConsoleOutput: true,
    enableDevLogging: true,
    logBoxName: 'example_app_logs',
    maxLogEntries: 100, // Keep only last 100 entries
  );
  
  final logger = HiveLogger(config);
  await logger.initialize();
  
  // Log app startup
  logInfo('Example app started');
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Hive Logger Example',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const LoggerDemoPage(),
    );
  }
}

class LoggerDemoPage extends StatefulWidget {
  const LoggerDemoPage({super.key});
  
  @override
  State<LoggerDemoPage> createState() => _LoggerDemoPageState();
}

class _LoggerDemoPageState extends State<LoggerDemoPage> {
  final logger = HiveLogger();
  List<LogEntry> logs = [];
  
  @override
  void initState() {
    super.initState();
    _loadLogs();
  }

  Future<void> _loadLogs() async {
    final allLogs = await logger.getAllLogs();
    setState(() {
      logs = allLogs.reversed.toList(); // Show newest first
    });
  }

  void _logMessage(String message, LogLevel level) async {
    logger.log(message, level: level);
    await _loadLogs(); // Refresh the list
  }

  Future<void> _exportLogs() async {
    try {
      final filePath = await logger.exportLogsToFile(filePrefix: 'example_app');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Logs exported to: $filePath')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e')),
        );
      }
    }
  }

  Future<void> _clearLogs() async {
    await logger.clearLogs();
    await _loadLogs();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Logs cleared')),
      );
    }
  }

  Color _getLevelColor(LogLevel level) {
    switch (level) {
      case LogLevel.debug:
        return Colors.grey;
      case LogLevel.info:
        return Colors.blue;
      case LogLevel.warning:
        return Colors.orange;
      case LogLevel.error:
        return Colors.red;
      case LogLevel.critical:
        return Colors.purple;
    }
  }

  IconData _getLevelIcon(LogLevel level) {
    switch (level) {
      case LogLevel.debug:
        return Icons.bug_report;
      case LogLevel.info:
        return Icons.info;
      case LogLevel.warning:
        return Icons.warning;
      case LogLevel.error:
        return Icons.error;
      case LogLevel.critical:
        return Icons.dangerous;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Flutter Hive Logger Demo'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            onPressed: _exportLogs,
            icon: const Icon(Icons.file_download),
            tooltip: 'Export Logs',
          ),
          IconButton(
            onPressed: _clearLogs,
            icon: const Icon(Icons.clear_all),
            tooltip: 'Clear Logs',
          ),
        ],
      ),
      body: Column(
        children: [
          // Log buttons
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Wrap(
              spacing: 8.0,
              runSpacing: 8.0,
              children: [
                ElevatedButton.icon(
                  onPressed: () => _logMessage('Debug message at ${DateTime.now()}', LogLevel.debug),
                  icon: const Icon(Icons.bug_report, color: Colors.grey),
                  label: const Text('Debug'),
                ),
                ElevatedButton.icon(
                  onPressed: () => _logMessage('Info message at ${DateTime.now()}', LogLevel.info),
                  icon: const Icon(Icons.info, color: Colors.blue),
                  label: const Text('Info'),
                ),
                ElevatedButton.icon(
                  onPressed: () => _logMessage('Warning message at ${DateTime.now()}', LogLevel.warning),
                  icon: const Icon(Icons.warning, color: Colors.orange),
                  label: const Text('Warning'),
                ),
                ElevatedButton.icon(
                  onPressed: () => _logMessage('Error message at ${DateTime.now()}', LogLevel.error),
                  icon: const Icon(Icons.error, color: Colors.red),
                  label: const Text('Error'),
                ),
                ElevatedButton.icon(
                  onPressed: () => _logMessage('Critical message at ${DateTime.now()}', LogLevel.critical),
                  icon: const Icon(Icons.dangerous, color: Colors.purple),
                  label: const Text('Critical'),
                ),
              ],
            ),
          ),
          const Divider(),
          // Log count
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total Logs: ${logs.length}', style: Theme.of(context).textTheme.titleMedium),
                TextButton(
                  onPressed: _loadLogs,
                  child: const Text('Refresh'),
                ),
              ],
            ),
          ),
          // Log list
          Expanded(
            child: logs.isEmpty
                ? const Center(
                    child: Text('No logs yet. Tap the buttons above to create some!'),
                  )
                : ListView.builder(
                    itemCount: logs.length,
                    itemBuilder: (context, index) {
                      final log = logs[index];
                      final levelColor = _getLevelColor(log.level);
                      final levelIcon = _getLevelIcon(log.level);
                      
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        child: ListTile(
                          leading: Icon(levelIcon, color: levelColor),
                          title: Text(log.message),
                          subtitle: Text(
                            '${log.timestamp.toLocal().toString().split('.')[0]} • ${log.level.name.toUpperCase()}',
                            style: TextStyle(color: levelColor),
                          ),
                          dense: true,
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}