import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import '../data/database_helper.dart';

class BackupService {
  static final DatabaseHelper _dbHelper = DatabaseHelper();

  /// Export all data to a JSON file.
  /// Returns the file path if successful, null otherwise.
  static Future<String?> exportData() async {
    try {
      final data = await _dbHelper.getAllDataAsJson();
      final jsonString = const JsonEncoder.withIndent('  ').convert(data);

      final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-').split('.').first;
      final fileName = 'guia_turistico_backup_$timestamp.json';

      // Get a temporary directory to save the file first
      final tempDir = await getTemporaryDirectory();
      final tempFile = File('${tempDir.path}/$fileName');
      await tempFile.writeAsString(jsonString);

      // Let user choose where to save
      final result = await FilePicker.platform.saveFile(
        dialogTitle: 'Exportar Dados',
        fileName: fileName,
        type: FileType.custom,
        allowedExtensions: ['json'],
        bytes: utf8.encode(jsonString),
      );

      if (result != null) {
        // On some platforms, saveFile returns a path; on others, bytes are written directly
        try {
          final outFile = File(result);
          if (!await outFile.exists()) {
            await outFile.writeAsString(jsonString);
          }
        } catch (_) {
          // bytes param handled it
        }
        return result;
      }

      return null;
    } catch (e) {
      debugPrint('Error exporting data: $e');
      return null;
    }
  }

  /// Import data from a JSON file.
  /// Returns true if successful.
  static Future<bool> importData() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        allowMultiple: false,
      );

      if (result == null || result.files.isEmpty) return false;

      String jsonString;

      // Try to read from path first, then from bytes
      if (result.files.first.path != null) {
        final file = File(result.files.first.path!);
        jsonString = await file.readAsString();
      } else if (result.files.first.bytes != null) {
        jsonString = utf8.decode(result.files.first.bytes!);
      } else {
        return false;
      }

      final data = json.decode(jsonString) as Map<String, dynamic>;

      // Validate basic structure
      if (!data.containsKey('districts') && !data.containsKey('categories')) {
        throw FormatException('Ficheiro JSON inválido: estrutura não reconhecida.');
      }

      // If old format (single district file), wrap it
      if (!data.containsKey('districts') && data.containsKey('categories')) {
        final wrapped = {
          'version': 2,
          'districts': [data],
          'favoriteIds': <int>[],
        };
        await _dbHelper.importFromJson(wrapped);
      } else {
        await _dbHelper.importFromJson(data);
      }

      return true;
    } catch (e) {
      debugPrint('Error importing data: $e');
      return false;
    }
  }

  /// Export data as a JSON string (for sharing, etc.)
  static Future<String> exportAsString() async {
    final data = await _dbHelper.getAllDataAsJson();
    return const JsonEncoder.withIndent('  ').convert(data);
  }
}

