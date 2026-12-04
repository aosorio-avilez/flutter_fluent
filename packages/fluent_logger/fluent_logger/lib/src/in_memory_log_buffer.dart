import 'dart:collection';

import 'package:fluent_logger_api/fluent_logger_api.dart';

/// A bounded in-memory [LogObserver] that retains the most recent
/// [FluentLogRecord] entries for QA inspection or bug reports.
class InMemoryLogBuffer extends LogObserver {
  /// Creates an [InMemoryLogBuffer] retaining up to [maxEntries] records.
  new({this.maxEntries = 200, this.minLevel = FluentLogLevel.debug})
    : assert(maxEntries > 0, 'maxEntries must be greater than zero');

  /// Maximum number of log entries retained before evicting the oldest entry.
  final int maxEntries;

  /// Minimum severity level stored in this buffer.
  final FluentLogLevel minLevel;

  final ListQueue<FluentLogRecord> _records = ListQueue<FluentLogRecord>();

  /// Returns an unmodifiable snapshot of the retained log records.
  List<FluentLogRecord> get records =>
      List<FluentLogRecord>.unmodifiable(_records);

  @override
  void onLog(FluentLogRecord record) {
    if (record.level.index < minLevel.index) return;
    if (_records.length >= maxEntries) {
      _records.removeFirst();
    }
    _records.addLast(record);
  }

  /// Clears all stored log entries.
  void clear() => _records.clear();
}
