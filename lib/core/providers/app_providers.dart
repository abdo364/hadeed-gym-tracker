import 'dart:async';
import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/hadeed_repository.dart';
import '../../domain/models/models.dart';
import '../db/app_database.dart';
import '../haptics/haptics.dart';
import '../notifications/notification_service.dart';

final repositoryProvider = FutureProvider<HadeedRepository>((ref) async {
  final db = await AppDatabase.instance;
  return HadeedRepository(db);
});

/// Bilingual locale controller: defaults to Egyptian Arabic (`ar`),
/// switches live to English (`en`) and persists to SQLite.
class LocaleNotifier extends Notifier<Locale> {
  @override
  Locale build() {
    _loadSaved();
    return const Locale('ar');
  }

  Future<void> _loadSaved() async {
    final repo = await ref.read(repositoryProvider.future);
    final code = await repo.getLocaleCode();
    if (code != state.languageCode) {
      state = Locale(code);
    }
  }

  Future<void> setLocale(String languageCode) async {
    state = Locale(languageCode);
    final repo = await ref.read(repositoryProvider.future);
    await repo.setLocaleCode(languageCode);
  }
}

final localeProvider =
    NotifierProvider<LocaleNotifier, Locale>(LocaleNotifier.new);

/// Exercise list provider.
class ExercisesNotifier extends AsyncNotifier<List<Exercise>> {
  @override
  Future<List<Exercise>> build() async {
    final repo = await ref.watch(repositoryProvider.future);
    return repo.getExercises();
  }

  Future<void> refresh() async {
    final repo = await ref.read(repositoryProvider.future);
    state = AsyncData(await repo.getExercises());
  }

  Future<void> save(Exercise exercise) async {
    final repo = await ref.read(repositoryProvider.future);
    await repo.upsertExercise(exercise);
    await refresh();
  }

  Future<void> updateNote(String exerciseId, String note) async {
    final repo = await ref.read(repositoryProvider.future);
    await repo.updateExerciseNote(exerciseId, note);
    await refresh();
  }

  Future<void> updateRestSeconds(String exerciseId, int seconds) async {
    final repo = await ref.read(repositoryProvider.future);
    await repo.updateExerciseRestSeconds(exerciseId, seconds);
    await refresh();
  }

  Future<void> deleteOrArchive(String exerciseId) async {
    final repo = await ref.read(repositoryProvider.future);
    await repo.deleteOrArchiveExercise(exerciseId);
    await refresh();
  }
}

final exercisesProvider =
    AsyncNotifierProvider<ExercisesNotifier, List<Exercise>>(
        ExercisesNotifier.new);

/// Workout templates provider.
class TemplatesNotifier extends AsyncNotifier<List<WorkoutTemplate>> {
  @override
  Future<List<WorkoutTemplate>> build() async {
    final repo = await ref.watch(repositoryProvider.future);
    return repo.getTemplates();
  }

  Future<void> refresh() async {
    final repo = await ref.read(repositoryProvider.future);
    state = AsyncData(await repo.getTemplates());
  }

  Future<void> save(WorkoutTemplate template) async {
    final repo = await ref.read(repositoryProvider.future);
    await repo.saveTemplate(template);
    await refresh();
  }

  Future<void> delete(String id) async {
    final repo = await ref.read(repositoryProvider.future);
    await repo.deleteTemplate(id);
    await refresh();
  }
}

final templatesProvider =
    AsyncNotifierProvider<TemplatesNotifier, List<WorkoutTemplate>>(
        TemplatesNotifier.new);

/// Active workout check (for Home screen "Resume Workout" banner).
final activeWorkoutProvider = FutureProvider<Workout?>((ref) async {
  final repo = await ref.watch(repositoryProvider.future);
  return repo.getActiveWorkout();
});

final weeklyWorkoutCountProvider = FutureProvider<int>((ref) async {
  final repo = await ref.watch(repositoryProvider.future);
  return repo.getWorkoutCountThisWeek();
});

final recentWorkoutsProvider = FutureProvider<List<Workout>>((ref) async {
  final repo = await ref.watch(repositoryProvider.future);
  return repo.getRecentWorkouts(limit: 30);
});

final lastBackupDateProvider = FutureProvider<DateTime?>((ref) async {
  final repo = await ref.watch(repositoryProvider.future);
  return repo.getLastBackupDate();
});

/// Rest Timer state backed by a target [endTime] UTC epoch so it stays
/// accurate when the phone sleeps or the screen locks.
class RestTimerState {
  const RestTimerState({
    this.isRunning = false,
    this.endTime,
    this.totalSeconds = 90,
    this.remainingSeconds = 0,
    this.exerciseName = '',
  });

  final bool isRunning;
  final DateTime? endTime;
  final int totalSeconds;
  final int remainingSeconds;
  final String exerciseName;

  double get progress {
    if (totalSeconds <= 0) return 0;
    return (remainingSeconds / totalSeconds).clamp(0.0, 1.0);
  }
}

class RestTimerNotifier extends Notifier<RestTimerState> {
  Timer? _ticker;
  String _doneTitle = 'Rest finished!';
  String _doneBody = 'Time for your next set!';
  String _ongoingTitle = 'Rest Timer';

  @override
  RestTimerState build() {
    ref.onDispose(() => _ticker?.cancel());
    return const RestTimerState();
  }

  Future<void> start({
    required int seconds,
    required String exerciseName,
    required String doneTitle,
    required String doneBody,
    required String ongoingTitle,
  }) async {
    _doneTitle = doneTitle;
    _doneBody = doneBody;
    _ongoingTitle = ongoingTitle;

    final clamped = seconds < 5 ? 5 : seconds;
    final endTime = DateTime.now().add(Duration(seconds: clamped));

    state = RestTimerState(
      isRunning: true,
      endTime: endTime,
      totalSeconds: clamped,
      remainingSeconds: clamped,
      exerciseName: exerciseName,
    );

    _startTicker();
    await NotificationService.instance.scheduleRestTimerDone(
      endTime: endTime,
      title: doneTitle,
      body: doneBody,
      ongoingTitle: '$ongoingTitle • $exerciseName',
    );
  }

  Future<void> adjust(int deltaSeconds) async {
    if (!state.isRunning || state.endTime == null) return;
    final newEnd = state.endTime!.add(Duration(seconds: deltaSeconds));
    final remaining = newEnd.difference(DateTime.now()).inSeconds;
    if (remaining <= 0) {
      await skip();
      return;
    }
    final newTotal = remaining > state.totalSeconds ? remaining : state.totalSeconds;
    state = RestTimerState(
      isRunning: true,
      endTime: newEnd,
      totalSeconds: newTotal,
      remainingSeconds: remaining,
      exerciseName: state.exerciseName,
    );
    await NotificationService.instance.scheduleRestTimerDone(
      endTime: newEnd,
      title: _doneTitle,
      body: _doneBody,
      ongoingTitle: '$_ongoingTitle • ${state.exerciseName}',
    );
  }

  Future<void> skip() async {
    _ticker?.cancel();
    state = const RestTimerState();
    await NotificationService.instance.cancelRestTimer();
  }

  /// Called when the app returns from background/lock screen.
  void syncWithClock() {
    if (!state.isRunning || state.endTime == null) return;
    final rem = state.endTime!.difference(DateTime.now()).inSeconds;
    if (rem <= 0) {
      _ticker?.cancel();
      state = const RestTimerState();
      AppHaptics.timerDone();
    } else {
      state = RestTimerState(
        isRunning: true,
        endTime: state.endTime,
        totalSeconds: state.totalSeconds,
        remainingSeconds: rem,
        exerciseName: state.exerciseName,
      );
    }
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!state.isRunning || state.endTime == null) {
        _ticker?.cancel();
        return;
      }
      final rem = (state.endTime!.difference(DateTime.now()).inMilliseconds /
              1000)
          .ceil();
      if (rem <= 0) {
        _ticker?.cancel();
        state = const RestTimerState();
        AppHaptics.timerDone();
        NotificationService.instance.cancelRestTimer();
      } else {
        state = RestTimerState(
          isRunning: true,
          endTime: state.endTime,
          totalSeconds: state.totalSeconds,
          remainingSeconds: rem,
          exerciseName: state.exerciseName,
        );
      }
    });
  }
}

final restTimerProvider =
    NotifierProvider<RestTimerNotifier, RestTimerState>(RestTimerNotifier.new);

/// Invalidate all data-dependent providers after backup import.
void invalidateAllDataProviders(WidgetRef ref) {
  ref.invalidate(exercisesProvider);
  ref.invalidate(templatesProvider);
  ref.invalidate(activeWorkoutProvider);
  ref.invalidate(weeklyWorkoutCountProvider);
  ref.invalidate(recentWorkoutsProvider);
  ref.invalidate(lastBackupDateProvider);
}
