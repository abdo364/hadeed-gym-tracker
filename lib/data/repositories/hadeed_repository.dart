import 'package:sqflite/sqflite.dart';

import '../../domain/models/models.dart';
import '../../domain/services/backup_service.dart';

class HadeedRepository {
  HadeedRepository(this.db);

  final Database db;

  // ---------------------------------------------------------------------------
  // Settings
  // ---------------------------------------------------------------------------

  Future<String?> getSetting(String key) async {
    final rows = await db.query(
      'app_settings',
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first['value'] as String?;
  }

  Future<void> setSetting(String key, String value) async {
    await db.insert(
      'app_settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<String> getLocaleCode() async => (await getSetting('locale')) ?? 'ar';
  Future<void> setLocaleCode(String code) => setSetting('locale', code);

  Future<int> getDefaultRestSeconds() async {
    final raw = await getSetting('default_rest_seconds');
    return int.tryParse(raw ?? '') ?? 90;
  }

  Future<void> setDefaultRestSeconds(int seconds) =>
      setSetting('default_rest_seconds', seconds.toString());

  Future<bool> getWeeklyBackupReminder() async {
    final raw = await getSetting('weekly_backup_reminder');
    return (raw ?? '1') == '1';
  }

  Future<void> setWeeklyBackupReminder(bool enabled) =>
      setSetting('weekly_backup_reminder', enabled ? '1' : '0');

  Future<DateTime?> getLastBackupDate() async {
    final raw = await getSetting('last_backup_at');
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw)?.toLocal();
  }

  Future<void> setLastBackupDate(DateTime date) =>
      setSetting('last_backup_at', date.toUtc().toIso8601String());

  // ---------------------------------------------------------------------------
  // Exercises
  // ---------------------------------------------------------------------------

  Future<List<Exercise>> getExercises({bool includeArchived = false}) async {
    final rows = await db.query(
      'exercises',
      where: includeArchived ? null : 'is_archived = 0',
      orderBy: 'muscle_group ASC, is_custom DESC, name_en ASC',
    );
    return rows.map(Exercise.fromMap).toList();
  }

  Future<Exercise?> getExerciseById(String id) async {
    final rows = await db.query(
      'exercises',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Exercise.fromMap(rows.first);
  }

  Future<void> upsertExercise(Exercise exercise) async {
    await db.insert(
      'exercises',
      exercise.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateExerciseNote(String exerciseId, String note) async {
    await db.update(
      'exercises',
      {'note': note},
      where: 'id = ?',
      whereArgs: [exerciseId],
    );
  }

  Future<void> updateExerciseRestSeconds(String exerciseId, int seconds) async {
    await db.update(
      'exercises',
      {'rest_seconds': seconds},
      where: 'id = ?',
      whereArgs: [exerciseId],
    );
  }

  /// Archives an exercise if past workout logs reference it; otherwise deletes it.
  Future<void> deleteOrArchiveExercise(String exerciseId) async {
    final usedInSets = Sqflite.firstIntValue(await db.rawQuery(
          'SELECT COUNT(*) FROM workout_sets WHERE exercise_id = ?',
          [exerciseId],
        )) ??
        0;
    if (usedInSets > 0) {
      await db.update(
        'exercises',
        {'is_archived': 1},
        where: 'id = ?',
        whereArgs: [exerciseId],
      );
      await db.delete(
        'template_exercises',
        where: 'exercise_id = ?',
        whereArgs: [exerciseId],
      );
    } else {
      await db.delete('exercises', where: 'id = ?', whereArgs: [exerciseId]);
    }
  }

  // ---------------------------------------------------------------------------
  // Templates
  // ---------------------------------------------------------------------------

  Future<List<WorkoutTemplate>> getTemplates() async {
    final tplRows = await db.query(
      'templates',
      orderBy: 'sort_order ASC, updated_at DESC',
    );
    if (tplRows.isEmpty) return [];

    final teRows = await db.query(
      'template_exercises',
      orderBy: 'sort_order ASC',
    );
    final byTemplate = <String, List<TemplateExercise>>{};
    for (final row in teRows) {
      final te = TemplateExercise.fromMap(row);
      byTemplate.putIfAbsent(te.templateId, () => []).add(te);
    }

    return tplRows
        .map(
          (row) => WorkoutTemplate.fromMap(
            row,
            exercises: byTemplate[row['id'] as String] ?? const [],
          ),
        )
        .toList();
  }

  Future<void> saveTemplate(WorkoutTemplate template) async {
    await db.transaction((txn) async {
      await txn.insert(
        'templates',
        template.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await txn.delete(
        'template_exercises',
        where: 'template_id = ?',
        whereArgs: [template.id],
      );
      for (var i = 0; i < template.exercises.length; i++) {
        final item = template.exercises[i].copyWith(
          templateId: template.id,
          sortOrder: i,
        );
        await txn.insert('template_exercises', item.toMap());
      }
    });
  }

  Future<void> deleteTemplate(String templateId) async {
    await db.delete('templates', where: 'id = ?', whereArgs: [templateId]);
  }

  // ---------------------------------------------------------------------------
  // Workouts & Sets
  // ---------------------------------------------------------------------------

  Future<Workout?> getActiveWorkout() async {
    final rows = await db.query(
      'workouts',
      where: 'finished_at IS NULL',
      orderBy: 'started_at DESC',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Workout.fromMap(rows.first);
  }

  Future<void> createWorkout(Workout workout) async {
    await db.insert(
      'workouts',
      workout.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> finishWorkout({
    required String workoutId,
    required DateTime finishedAt,
    required int durationSeconds,
    required double totalVolume,
  }) async {
    await db.update(
      'workouts',
      {
        'finished_at': finishedAt.toUtc().toIso8601String(),
        'duration_seconds': durationSeconds,
        'total_volume': totalVolume,
      },
      where: 'id = ?',
      whereArgs: [workoutId],
    );
  }

  Future<void> discardWorkout(String workoutId) async {
    await db.delete('workouts', where: 'id = ?', whereArgs: [workoutId]);
  }

  Future<List<Workout>> getRecentWorkouts({int limit = 20}) async {
    final rows = await db.query(
      'workouts',
      where: 'finished_at IS NOT NULL',
      orderBy: 'finished_at DESC',
      limit: limit,
    );
    return rows.map(Workout.fromMap).toList();
  }

  Future<int> getTotalCompletedWorkouts() async {
    final res = await db.rawQuery(
      'SELECT COUNT(*) FROM workouts WHERE finished_at IS NOT NULL',
    );
    return Sqflite.firstIntValue(res) ?? 0;
  }

  Future<int> getWorkoutCountThisWeek() async {
    final now = DateTime.now();
    // Week starts Saturday in Egypt (or Monday if standard; last 7 days rolling is clear and intuitive)
    final sevenDaysAgo = now.subtract(const Duration(days: 7)).toUtc();
    final res = await db.rawQuery(
      'SELECT COUNT(*) FROM workouts WHERE finished_at IS NOT NULL AND finished_at >= ?',
      [sevenDaysAgo.toIso8601String()],
    );
    return Sqflite.firstIntValue(res) ?? 0;
  }

  Future<List<WorkoutSet>> getSetsForWorkout(String workoutId) async {
    final rows = await db.query(
      'workout_sets',
      where: 'workout_id = ?',
      whereArgs: [workoutId],
      orderBy: 'set_order ASC',
    );
    return rows.map(WorkoutSet.fromMap).toList();
  }

  Future<int> getSetCountForWorkout(String workoutId) async {
    final res = await db.rawQuery(
      'SELECT COUNT(*) FROM workout_sets WHERE workout_id = ? AND is_completed = 1',
      [workoutId],
    );
    return Sqflite.firstIntValue(res) ?? 0;
  }

  Future<void> upsertSet(WorkoutSet set) async {
    await db.insert(
      'workout_sets',
      set.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteSet(String setId) async {
    await db.delete('workout_sets', where: 'id = ?', whereArgs: [setId]);
  }

  /// Returns all completed sets from the most recent finished workout
  /// that included [exerciseId]. Used for prefill and the "آخر مرة" hint.
  Future<List<WorkoutSet>> getLastSessionSets(
    String exerciseId, {
    String? excludeWorkoutId,
  }) async {
    final args = <dynamic>[exerciseId];
    var excludeClause = '';
    if (excludeWorkoutId != null) {
      excludeClause = 'AND w.id != ?';
      args.add(excludeWorkoutId);
    }

    final workoutRows = await db.rawQuery('''
      SELECT w.id
      FROM workouts w
      INNER JOIN workout_sets ws ON ws.workout_id = w.id
      WHERE ws.exercise_id = ?
        AND ws.is_completed = 1
        AND w.finished_at IS NOT NULL
        $excludeClause
      ORDER BY w.finished_at DESC
      LIMIT 1
    ''', args);

    if (workoutRows.isEmpty) return [];
    final lastWorkoutId = workoutRows.first['id'] as String;

    final setRows = await db.query(
      'workout_sets',
      where: 'workout_id = ? AND exercise_id = ? AND is_completed = 1',
      whereArgs: [lastWorkoutId, exerciseId],
      orderBy: 'set_order ASC',
    );
    return setRows.map(WorkoutSet.fromMap).toList();
  }

  // ---------------------------------------------------------------------------
  // Backup
  // ---------------------------------------------------------------------------

  Future<String> exportBackupJson() => BackupService.exportToJson(db);
  Future<BackupStats> getBackupStats() => BackupService.readCurrentStats(db);
  Future<void> importBackup(ParsedBackup backup, BackupImportMode mode) =>
      BackupService.importBackup(db, backup, mode: mode);
}
