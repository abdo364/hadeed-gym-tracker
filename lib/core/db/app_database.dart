import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'seed_data.dart';

class AppDatabase {
  AppDatabase._();

  static const int schemaVersion = 1;
  static const String dbName = 'hadeed.db';

  static Database? _instance;

  static Future<Database> get instance async {
    if (_instance != null) return _instance!;
    final dbPath = await getDatabasesPath();
    final fullPath = p.join(dbPath, dbName);
    _instance = await openDatabase(
      fullPath,
      version: schemaVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: createSchemaAndSeed,
    );
    return _instance!;
  }

  /// Creates the full schema and optionally seeds starter data.
  /// Public so unit tests can initialize in-memory SQLite databases identically.
  static Future<void> createSchemaAndSeed(
    Database db,
    int version, {
    bool seed = true,
  }) async {
    await db.execute('''
      CREATE TABLE exercises (
        id TEXT PRIMARY KEY,
        name_ar TEXT NOT NULL DEFAULT '',
        name_en TEXT NOT NULL DEFAULT '',
        muscle_group TEXT NOT NULL,
        equipment_type TEXT NOT NULL,
        note TEXT NOT NULL DEFAULT '',
        rest_seconds INTEGER NOT NULL DEFAULT 90,
        is_custom INTEGER NOT NULL DEFAULT 0,
        is_archived INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE templates (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        sort_order INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE template_exercises (
        id TEXT PRIMARY KEY,
        template_id TEXT NOT NULL,
        exercise_id TEXT NOT NULL,
        sort_order INTEGER NOT NULL,
        target_sets INTEGER NOT NULL DEFAULT 3,
        target_reps INTEGER NOT NULL DEFAULT 10,
        rest_seconds_override INTEGER,
        FOREIGN KEY (template_id) REFERENCES templates (id) ON DELETE CASCADE,
        FOREIGN KEY (exercise_id) REFERENCES exercises (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE workouts (
        id TEXT PRIMARY KEY,
        template_id TEXT,
        name TEXT NOT NULL,
        started_at TEXT NOT NULL,
        finished_at TEXT,
        duration_seconds INTEGER NOT NULL DEFAULT 0,
        total_volume REAL NOT NULL DEFAULT 0,
        notes TEXT NOT NULL DEFAULT '',
        FOREIGN KEY (template_id) REFERENCES templates (id) ON DELETE SET NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE workout_sets (
        id TEXT PRIMARY KEY,
        workout_id TEXT NOT NULL,
        exercise_id TEXT NOT NULL,
        set_order INTEGER NOT NULL,
        weight REAL NOT NULL DEFAULT 0,
        reps INTEGER NOT NULL DEFAULT 0,
        duration_seconds INTEGER NOT NULL DEFAULT 0,
        set_type TEXT NOT NULL DEFAULT 'working',
        is_completed INTEGER NOT NULL DEFAULT 0,
        is_pr_weight INTEGER NOT NULL DEFAULT 0,
        is_pr_reps INTEGER NOT NULL DEFAULT 0,
        is_pr_1rm INTEGER NOT NULL DEFAULT 0,
        completed_at TEXT,
        FOREIGN KEY (workout_id) REFERENCES workouts (id) ON DELETE CASCADE,
        FOREIGN KEY (exercise_id) REFERENCES exercises (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_workout_sets_exercise
      ON workout_sets (exercise_id, is_completed)
    ''');

    await db.execute('''
      CREATE INDEX idx_workout_sets_workout
      ON workout_sets (workout_id, set_order)
    ''');

    await db.execute('''
      CREATE TABLE body_weights (
        id TEXT PRIMARY KEY,
        weight_kg REAL NOT NULL,
        measured_at TEXT NOT NULL,
        note TEXT NOT NULL DEFAULT ''
      )
    ''');

    await db.execute('''
      CREATE TABLE app_settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');

    if (seed) {
      await _seedDefaults(db);
    }
  }

  static Future<void> _seedDefaults(Database db) async {
    final batch = db.batch();

    for (final ex in SeedData.exercises) {
      batch.insert('exercises', ex.toMap(),
          conflictAlgorithm: ConflictAlgorithm.ignore);
    }

    for (final tpl in SeedData.templates) {
      batch.insert('templates', tpl.toMap(),
          conflictAlgorithm: ConflictAlgorithm.ignore);
      for (final te in tpl.exercises) {
        batch.insert('template_exercises', te.toMap(),
            conflictAlgorithm: ConflictAlgorithm.ignore);
      }
    }

    batch.insert('app_settings', {'key': 'locale', 'value': 'ar'},
        conflictAlgorithm: ConflictAlgorithm.ignore);
    batch.insert('app_settings', {'key': 'default_rest_seconds', 'value': '90'},
        conflictAlgorithm: ConflictAlgorithm.ignore);
    batch.insert('app_settings', {'key': 'bar_weight', 'value': '20'},
        conflictAlgorithm: ConflictAlgorithm.ignore);
    batch.insert(
      'app_settings',
      {'key': 'available_plates', 'value': '[25,20,15,10,5,2.5,1.25]'},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
    batch.insert(
      'app_settings',
      {'key': 'weekly_backup_reminder', 'value': '1'},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );

    await batch.commit(noResult: true);
  }
}
