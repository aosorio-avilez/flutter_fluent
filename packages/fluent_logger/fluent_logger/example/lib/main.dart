import 'package:flutter/foundation.dart';
import 'package:flutter_fluent_logger/flutter_fluent_logger.dart';
import 'package:material_ui/material_ui.dart';

final logBuffer = InMemoryLogBuffer(maxEntries: 50);

final config = LoggerConfig(
  enableLog: kDebugMode,
  globalLogName: 'App',
  observers: [logBuffer],
);

void main() async {
  await Fluent.build([LoggerModule(config: config)]);

  runApp(const MainApp());
}

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  @override
  void initState() {
    super.initState();
    Fluent.get<LoggerApi>().logInfo(
      'Demo initialized',
      metadata: const {'screen': 'home'},
    );
  }

  void _emitSampleLogs() {
    Fluent.get<LoggerApi>()
      ..logDebug('Debug event', metadata: const {'tap': true})
      ..logWarning('Low cache space')
      ..logError(
        'Sample error',
        error: StateError('Demo failure'),
        stackTrace: StackTrace.current,
      );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final records = logBuffer.records.reversed.toList();

    return MaterialApp(
      title: 'Fluent Logger Demo',
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Fluent Logger 1.0.0'),
          actions: [
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () {
                logBuffer.clear();
                setState(() {});
              },
            ),
          ],
        ),
        body: ListView.builder(
          itemCount: records.length,
          itemBuilder: (context, index) {
            final record = records[index];
            return ListTile(
              title: Text(
                '[${record.level.name.toUpperCase()}] ${record.message}',
              ),
              subtitle: Text(
                '${record.timestamp.toIso8601String()}'
                '${record.metadata != null ? ' • ${record.metadata}' : ''}',
              ),
            );
          },
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: _emitSampleLogs,
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}
