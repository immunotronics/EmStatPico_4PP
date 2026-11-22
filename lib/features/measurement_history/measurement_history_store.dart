import 'dart:convert';
import 'dart:io';

import 'measurement_record.dart';

class MeasurementHistoryStore {
  String get _separator => Platform.pathSeparator;

  String get dataDirectoryPath {
    final appData = Platform.environment['APPDATA'];
    final userProfile = Platform.environment['USERPROFILE'];
    final baseDirectory = appData?.isNotEmpty == true
        ? appData!
        : userProfile == null
        ? Directory.current.path
        : '$userProfile${_separator}AppData${_separator}Roaming';
    return '$baseDirectory${_separator}ImmunoTronics${_separator}EmStat Pico 4PP';
  }

  String get historyFilePath =>
      '$dataDirectoryPath${_separator}measurement_history.json';

  String get exportDirectoryPath {
    final userProfile = Platform.environment['USERPROFILE'];
    final baseDirectory = userProfile ?? Directory.current.path;
    return '$baseDirectory${_separator}Documents${_separator}EmStat Pico 4PP${_separator}Exports';
  }

  String get _settingsFilePath =>
      '$dataDirectoryPath${_separator}settings.json';

  Future<List<MeasurementRecord>> loadRecords() async {
    final file = File(historyFilePath);
    if (!await file.exists()) return [];

    final decoded = jsonDecode(await file.readAsString());
    if (decoded is! List) {
      throw const FormatException('Measurement history must be a JSON list.');
    }
    return decoded
        .map(
          (item) => MeasurementRecord.fromJson(
            Map<String, dynamic>.from(item as Map),
          ),
        )
        .toList();
  }

  Future<bool> loadAutosaveEnabled() async {
    final file = File(_settingsFilePath);
    if (!await file.exists()) return true;
    final decoded = jsonDecode(await file.readAsString());
    if (decoded is Map && decoded['autoSaveEnabled'] is bool) {
      return decoded['autoSaveEnabled'] as bool;
    }
    return true;
  }

  Future<void> saveRecords(List<MeasurementRecord> records) async {
    await _writeJson(
      File(historyFilePath),
      records.map((record) => record.toJson()).toList(),
    );
  }

  Future<void> saveAutosaveEnabled(bool enabled) async {
    await _writeJson(
      File(_settingsFilePath),
      {'autoSaveEnabled': enabled},
    );
  }

  Future<String> exportRecord(MeasurementRecord record) async {
    final directory = Directory(exportDirectoryPath);
    await directory.create(recursive: true);
    final safeMethod = _safeFilePart(record.method);
    final safeId = _safeFilePart(record.id);
    final file = File(
      '${directory.path}${_separator}${safeMethod}_$safeId.json',
    );
    await _writeJson(file, record.toJson());
    return file.path;
  }

  Future<String> exportAll(List<MeasurementRecord> records) async {
    if (records.isEmpty) {
      throw StateError('There are no completed measurements to export.');
    }
    final directory = Directory(exportDirectoryPath);
    await directory.create(recursive: true);
    final timestamp = _fileTimestamp(DateTime.now());
    final file = File(
      '${directory.path}${_separator}EmStat_Pico_4PP_all_$timestamp.json',
    );
    await _writeJson(file, {
      'application': 'EmStat Pico 4PP',
      'exportedAt': DateTime.now().toIso8601String(),
      'measurements': records.map((record) => record.toJson()).toList(),
    });
    return file.path;
  }

  Future<void> _writeJson(File file, Object value) async {
    await file.parent.create(recursive: true);
    await file.writeAsString(
      const JsonEncoder.withIndent('  ').convert(value),
      flush: true,
    );
  }

  String _safeFilePart(String value) => value
      .trim()
      .replaceAll(RegExp(r'[^A-Za-z0-9_-]+'), '_')
      .replaceAll(RegExp(r'^_+|_+$'), '');

  String _fileTimestamp(DateTime value) {
    String twoDigits(int number) => number.toString().padLeft(2, '0');
    return '${value.year}${twoDigits(value.month)}${twoDigits(value.day)}_'
        '${twoDigits(value.hour)}${twoDigits(value.minute)}${twoDigits(value.second)}_'
        '${value.millisecond.toString().padLeft(3, "0")}'
        '${value.microsecond.toString().padLeft(3, "0")}';
  }
}
