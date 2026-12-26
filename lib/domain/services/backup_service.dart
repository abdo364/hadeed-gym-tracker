import 'dart:convert';

import 'package:sqflite/sqflite.dart';

class BackupFormatException implements Exception {
  BackupFormatException(this.message);
  final String message;

  @override
  String toString() => message;
}

class BackupStats {
  const BackupStats({
    required this.workouts,
    required this.sets,
    required this.templates,
    required this.exercises,
    required this.bodyWeights,
  });

  final int workouts;
  final int sets;
  final int templates;
  final int exercises;
  final int bodyWeights;
}

class ParsedBackup {
  const ParsedBackup({
    required this.schemaVersion,
    required this.exportedAt,
    required this.tables,
    required this.stats,
  });

  final int schemaVersion;
  final DateTime exportedAt;
  final Map<String, List<Map<String, dynamic>>> tables;
  final BackupStats stats;
}

enum BackupImportMode {
  merge,
  replace,
}

/// Pure SQLite JSON backup serializer, validator, and importer.
/// Never silently overwrites: callers must parse/preview first and pass
/// an explicit [BackupImportMode].
class BackupService {
  BackupService._();

  static const String appId = 'hadeed';
  static const int currentSchemaVersion = 1;

  static const List<String> _tableOrder = [
    'exercises',
    'templates',
    'template_exercises',
    'workouts',
    'workout_sets',
    'body_weights',
    'app_settings',
  ];

  static Future<String> exportToJson(Database db) async {
    final tables = <String, List<Map<String, dynamic>>>{};
    for (final table in _tableOrder) {
      final rows = await db.query(table);
      tables[table] = rows.map((r) => Map<String, dynamic>.from(r)).toList();
    }

    final payload = <String, dynamic>{
      'app': appId,
      'schema_version': currentSchemaVersion,
      'exported_at': DateTime.now().toUtc().toIso8601String(),
      'tables': tables,
    };

    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  static ParsedBackup parseAndValidate(String rawJson) {
    final dynamic decoded;
    try {
      decoded = jsonDecode(rawJson);
    } on FormatException catch (e) {
      throw BackupFormatException('Invalid JSON (${e.message})');
    }

    if (decoded is! Map<String, dynamic>) {
      throw BackupFormatException('Root value must be a JSON object');
    }

    if (decoded['app'] != appId) {
      throw BackupFormatException('Not a Hadeed backup file');
    }

    final version = decoded['schema_version'];
    if (version is! int || version < 1 || version > currentSchemaVersion) {
      throw BackupFormatException('Unsupported backup version: $version');
    }

    final exportedAtRaw = decoded['exported_at'];
    final DateTime exportedAt;
    try {
      if (exportedAtRaw is! String) throw const FormatException();
      exportedAt = DateTime.parse(exportedAtRaw).toLocal();
    } catch (_) {
      throw BackupFormatException('Invalid exported_at timestamp');
    }

    final rawTables = decoded['tables'];
    if (rawTables is! Map<String, dynamic>) {
      throw BackupFormatException('Missing tables object');
    }

    final parsedTables = <String, List<Map<String, dynamic>>>{};
    for (final table in _tableOrder) {
      final rawRows = rawTables[table];
      if (rawRows == null) {
        parsedTables[table] = [];
        continue;
      }
      if (rawRows is! List) {
        throw BackupFormatException('Table "$table" must be a list');
      }
      final rows = <Map<String, dynamic>>[];
      for (final item in rawRows) {
        if (item is! Map) {
          throw BackupFormatException('Invalid row inside "$table"');
        }
        rows.add(Map<String, dynamic>.from(item));
      }
      parsedTables[table] = rows;
    }

    final stats = BackupStats(
      workouts: parsedTables['workouts']!.length,
      sets: parsedTables['workout_sets']!.length,
      templates: parsedTables['templates']!.length,
      exercises: parsedTables['exercises']!.length,
      bodyWeights: parsedTables['body_weights']!.length,
    );

    return ParsedBackup(
      schemaVersion: version,
      exportedAt: exportedAt,
      tables: parsedTables,
      stats: stats,
    );
  }

  static Future<BackupStats> readCurrentStats(Database db) async {
    Future<int> count(String table) async {
      final res = await db.rawQuery('SELECT COUNT(*) AS c FROM $table');
      return Sqflite.firstIntValue(res) ?? 0;
    }

    return BackupStats(
      workouts: await count('workouts'),
      sets: await count('workout_sets'),
      templates: await count('templates'),
      exercises: await count('exercises'),
      bodyWeights: await count('body_weights'),
    );
  }

  static Future<void> importBackup(
    Database db,
    ParsedBackup backup, {
    required BackupImportMode mode,
  }) async {
    await db.transaction((txn) async {
      await txn.execute('PRAGMA foreign_keys = OFF');
      try {
        if (mode == BackupImportMode.replace) {
          for (final table in _tableOrder.reversed) {
            await txn.delete(table);
          }
        }

        final conflict = mode == BackupImportMode.replace
            ? ConflictAlgorithm.replace
            : ConflictAlgorithm.ignore;

        for (final table in _tableOrder) {
          final rows = backup.tables[table] ?? const [];
          for (final row in rows) {
            await txn.insert(table, row, conflictAlgorithm: conflict);
          }
        }
      } finally {
        await txn.execute('PRAGMA foreign_keys = ON');
      }
    });
  }
}
