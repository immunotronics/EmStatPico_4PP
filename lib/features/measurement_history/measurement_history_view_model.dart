import 'package:flutter/foundation.dart';

import 'measurement_history_store.dart';
import 'measurement_record.dart';

class MeasurementHistoryViewModel extends ChangeNotifier {
  MeasurementHistoryViewModel({MeasurementHistoryStore? store})
    : _store = store ?? MeasurementHistoryStore();

  final MeasurementHistoryStore _store;
  List<MeasurementRecord> records = [];
  bool autoSaveEnabled = true;
  bool isLoading = true;
  String? errorMessage;
  bool _disposed = false;

  String get historyFilePath => _store.historyFilePath;
  String get exportDirectoryPath => _store.exportDirectoryPath;

  Future<void> load() async {
    try {
      records = await _store.loadRecords();
      autoSaveEnabled = await _store.loadAutosaveEnabled();
      errorMessage = null;
    } catch (error) {
      errorMessage = 'Could not load measurement history: $error';
    } finally {
      isLoading = false;
      _notifyListeners();
    }
  }

  Future<void> setAutoSaveEnabled(bool enabled) async {
    autoSaveEnabled = enabled;
    errorMessage = null;
    _notifyListeners();
    try {
      await _store.saveAutosaveEnabled(enabled);
      if (enabled && records.isNotEmpty) {
        await _store.saveRecords(records);
      }
    } catch (error) {
      errorMessage = 'Could not save the auto-save preference: $error';
      _notifyListeners();
    }
  }

  /// Called by a measurement feature when a run completes.
  Future<void> addCompletedMeasurement(MeasurementRecord record) async {
    records = [record, ...records];
    errorMessage = null;
    if (autoSaveEnabled) {
      try {
        await _store.saveRecords(records);
      } catch (error) {
        errorMessage = 'Measurement completed, but auto-save failed: $error';
      }
    }
    _notifyListeners();
  }

  Future<String> saveMeasurement(MeasurementRecord record) =>
      _store.exportRecord(record);

  Future<String> saveAllMeasurements() => _store.exportAll(records);

  void _notifyListeners() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
