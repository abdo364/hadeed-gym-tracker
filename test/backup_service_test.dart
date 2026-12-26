import 'package:flutter_test/flutter_test.dart';
import 'package:hadeed/core/db/app_database.dart';
import 'package:hadeed/data/repositories/hadeed_repository.dart';
import 'package:hadeed/domain/models/models.dart';
import 'package:hadeed/domain/services/backup_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  Future<Database> openMemoryDb({bool seed = true}) async {
    return databaseFactory.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: AppDatabase.schemaVersion,
        onConfigure: (db) async => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: (db, v) =>
            AppDatabase.createSchemaAndSeed(db, v, seed: seed),
      ),
    );
  }

  group('BackupService', () {
    test('exports and re-imports full database via replace mode', () async {
      final sourceDb = await openMemoryDb(seed: true);
      final sourceRepo = HadeedRepository(sourceDb);

      final w = Workout(
        id: 'w_1',
        templateId: 'tpl_push',
        name: 'Push Day',
        startedAt: DateTime.utc(2026, 5, 1, 10, 0),
        finishedAt: DateTime.utc(2026, 5, 1, 11, 0),
        durationSeconds: 3600,
        totalVolume: 1800,
      );
      await sourceRepo.createWorkout(w);
      await sourceRepo.upsertSet(
        WorkoutSet(
          id: 's_1',
          workoutId: 'w_1',
          exerciseId: 'ex_bench_bar',
          setOrder: 0,
          weight: 60,
          reps: 10,
          isCompleted: true,
          completedAt: DateTime.utc(2026, 5, 1, 10, 10),
        ),
      );

      final json = await BackupService.exportToJson(sourceDb);
      final parsed = BackupService.parseAndValidate(json);

      expect(parsed.schemaVersion, 1);
      expect(parsed.stats.workouts, 1);
      expect(parsed.stats.sets, 1);
      expect(parsed.stats.templates, 3);
      expect(parsed.stats.exercises, greaterThanOrEqualTo(30));

      final targetDb = await openMemoryDb(seed: false);
      await BackupService.importBackup(
        targetDb,
        parsed,
        mode: BackupImportMode.replace,
      );

      final targetRepo = HadeedRepository(targetDb);
      final workouts = await targetRepo.getRecentWorkouts();
      expect(workouts.length, 1);
      expect(workouts.first.name, 'Push Day');

      final sets = await targetRepo.getSetsForWorkout('w_1');
      expect(sets.length, 1);
      expect(sets.first.weight, 60);
      expect(sets.first.reps, 10);

      await sourceDb.close();
      await targetDb.close();
    });

    test('merge mode preserves existing records without overwriting', () async {
      final dbA = await openMemoryDb(seed: true);
      final repoA = HadeedRepository(dbA);
      await repoA.createWorkout(
        Workout(
          id: 'w_a',
          name: 'From Backup',
          startedAt: DateTime.utc(2026, 5, 1, 10, 0),
          finishedAt: DateTime.utc(2026, 5, 1, 10, 45),
        ),
      );
      final backupJson = await BackupService.exportToJson(dbA);
      final parsed = BackupService.parseAndValidate(backupJson);

      final dbB = await openMemoryDb(seed: true);
      final repoB = HadeedRepository(dbB);
      await repoB.createWorkout(
        Workout(
          id: 'w_b',
          name: 'Local Existing',
          startedAt: DateTime.utc(2026, 5, 2, 10, 0),
          finishedAt: DateTime.utc(2026, 5, 2, 10, 45),
        ),
      );

      await BackupService.importBackup(
        dbB,
        parsed,
        mode: BackupImportMode.merge,
      );

      final workouts = await repoB.getRecentWorkouts();
      expect(workouts.length, 2);
      expect(
        workouts.map((w) => w.id).toSet(),
        containsAll(['w_a', 'w_b']),
      );

      await dbA.close();
      await dbB.close();
    });

    test('rejects invalid JSON and non-Hadeed files', () {
      expect(
        () => BackupService.parseAndValidate('not json at all'),
        throwsA(isA<BackupFormatException>()),
      );
      expect(
        () => BackupService.parseAndValidate(
          '{"app":"other","schema_version":1,"exported_at":"2026-01-01T00:00:00Z","tables":{}}',
        ),
        throwsA(isA<BackupFormatException>()),
      );
      expect(
        () => BackupService.parseAndValidate(
          '{"app":"hadeed","schema_version":99,"exported_at":"2026-01-01T00:00:00Z","tables":{}}',
        ),
        throwsA(isA<BackupFormatException>()),
      );
    });
  });

  group('HadeedRepository last session hint', () {
    test('returns sets from the most recent completed workout only', () async {
      final db = await openMemoryDb(seed: true);
      final repo = HadeedRepository(db);

      // Older workout
      await repo.createWorkout(
        Workout(
          id: 'w_old',
          name: 'Old',
          startedAt: DateTime.utc(2026, 4, 1, 10, 0),
          finishedAt: DateTime.utc(2026, 4, 1, 11, 0),
        ),
      );
      await repo.upsertSet(
        WorkoutSet(
          id: 's_old',
          workoutId: 'w_old',
          exerciseId: 'ex_bench_bar',
          setOrder: 0,
          weight: 50,
          reps: 10,
          isCompleted: true,
        ),
      );

      // Latest completed workout
      await repo.createWorkout(
        Workout(
          id: 'w_latest',
          name: 'Latest',
          startedAt: DateTime.utc(2026, 4, 8, 10, 0),
          finishedAt: DateTime.utc(2026, 4, 8, 11, 0),
        ),
      );
      await repo.upsertSet(
        WorkoutSet(
          id: 's_l1',
          workoutId: 'w_latest',
          exerciseId: 'ex_bench_bar',
          setOrder: 0,
          weight: 60,
          reps: 10,
          isCompleted: true,
        ),
      );
      await repo.upsertSet(
        WorkoutSet(
          id: 's_l2',
          workoutId: 'w_latest',
          exerciseId: 'ex_bench_bar',
          setOrder: 1,
          weight: 60,
          reps: 9,
          isCompleted: true,
        ),
      );

      final last = await repo.getLastSessionSets('ex_bench_bar');
      expect(last.length, 2);
      expect(last[0].weight, 60);
      expect(last[0].reps, 10);
      expect(last[1].reps, 9);

      await db.close();
    });
  });
}
