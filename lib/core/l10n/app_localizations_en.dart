// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Hadeed';

  @override
  String get navHome => 'Home';

  @override
  String get navTemplates => 'Routines';

  @override
  String get navProgress => 'Progress';

  @override
  String get navSettings => 'Settings';

  @override
  String get homeGreeting => 'Ready to lift?';

  @override
  String get homeStartEmpty => 'Start Empty Workout';

  @override
  String get homeResumeWorkout => 'Resume Workout';

  @override
  String get homeActiveSince => 'In progress';

  @override
  String get homeWorkoutsThisWeek => 'This week';

  @override
  String get homeYourRoutines => 'Your Routines';

  @override
  String get homeSeeAll => 'See all';

  @override
  String get homeNoRoutines => 'No routines yet. Create your first one!';

  @override
  String get homeBackupReminderTitle => 'Time for a backup';

  @override
  String get homeBackupReminderBody =>
      'Keep your workouts safe — export a backup copy.';

  @override
  String get homeBackupNow => 'Backup now';

  @override
  String homeExercisesCount(int count) {
    return '$count exercises';
  }

  @override
  String get routinesTitle => 'Workout Routines';

  @override
  String get routinesNew => 'New Routine';

  @override
  String get routinesEdit => 'Edit Routine';

  @override
  String get routinesNameHint => 'Routine name (e.g. Push, Pull, Legs)';

  @override
  String get routinesAddExercise => 'Add Exercise';

  @override
  String get routinesStart => 'Start';

  @override
  String get routinesSave => 'Save Routine';

  @override
  String get routinesDelete => 'Delete';

  @override
  String routinesDeleteConfirm(String name) {
    return 'Delete \"$name\"? Your past workout history won\'t be affected.';
  }

  @override
  String get routinesTargetSets => 'Sets';

  @override
  String get routinesTargetReps => 'Reps';

  @override
  String get routinesRestSeconds => 'Rest (s)';

  @override
  String get routinesEmpty => 'Tap + to build your first workout routine.';

  @override
  String get routinesNameRequired => 'Please enter a routine name';

  @override
  String get exercisesTitle => 'Exercise Library';

  @override
  String get exercisesSearchHint => 'Search exercises...';

  @override
  String get exercisesNew => 'New Exercise';

  @override
  String get exercisesEdit => 'Edit Exercise';

  @override
  String get exercisesNameAr => 'Name (Arabic)';

  @override
  String get exercisesNameEn => 'Name (English)';

  @override
  String get exercisesMuscleGroup => 'Muscle Group';

  @override
  String get exercisesEquipment => 'Equipment Type';

  @override
  String get exercisesDefaultRest => 'Default Rest (seconds)';

  @override
  String get exercisesNote => 'Persistent Note';

  @override
  String get exercisesNoteHint => 'e.g. Seat on 4, wide grip...';

  @override
  String exercisesDeleteConfirm(String name) {
    return 'Delete \"$name\"? Past logs referencing it will be archived.';
  }

  @override
  String get exercisesAll => 'All';

  @override
  String get exercisesPerHand => 'per hand';

  @override
  String get exercisesBodyweightHint => 'added weight (0 = BW)';

  @override
  String get exercisesTimeSeconds => 'sec';

  @override
  String get exercisesNameRequired => 'Please enter at least one name';

  @override
  String get exercisesEmpty => 'No matching exercises';

  @override
  String get exercisesCustomBadge => 'Custom';

  @override
  String get muscleChest => 'Chest';

  @override
  String get muscleBack => 'Back';

  @override
  String get muscleShoulders => 'Shoulders';

  @override
  String get muscleLegs => 'Legs';

  @override
  String get muscleArms => 'Arms';

  @override
  String get muscleCore => 'Core';

  @override
  String get equipBarbell => 'Barbell';

  @override
  String get equipDumbbell => 'Dumbbell (per hand)';

  @override
  String get equipBodyweight => 'Bodyweight';

  @override
  String get equipTime => 'Time-based';

  @override
  String get workoutDefaultName => 'Quick Workout';

  @override
  String get workoutFinish => 'Finish';

  @override
  String get workoutDiscard => 'Discard Workout';

  @override
  String get workoutDiscardConfirm =>
      'Discard this workout? Unsaved sets will be lost.';

  @override
  String get workoutAddExercise => 'Add Exercise';

  @override
  String get workoutAddSet => 'Add Set';

  @override
  String get workoutSet => 'Set';

  @override
  String get workoutWeightKg => 'kg';

  @override
  String get workoutReps => 'Reps';

  @override
  String get workoutSeconds => 'Sec';

  @override
  String workoutLastTime(String summary) {
    return 'Last time: $summary';
  }

  @override
  String get workoutNoLastTime => 'First time logging this exercise';

  @override
  String get workoutWarmup => 'Warm-up';

  @override
  String get workoutDrop => 'Drop';

  @override
  String get workoutWorking => 'Working';

  @override
  String get workoutSetDeleted => 'Set deleted';

  @override
  String get workoutUndo => 'Undo';

  @override
  String get workoutRemoveExercise => 'Remove exercise';

  @override
  String get workoutCompleteEmpty => 'Log at least one set before finishing.';

  @override
  String get workoutSaved => 'Workout saved!';

  @override
  String workoutSetsDone(int done, int total) {
    return '$done/$total sets';
  }

  @override
  String get summaryTitle => 'Workout Complete!';

  @override
  String get summaryDuration => 'Duration';

  @override
  String get summaryVolume => 'Volume';

  @override
  String get summarySets => 'Sets';

  @override
  String get summaryDone => 'Done';

  @override
  String get summaryNewPrs => 'New PRs';

  @override
  String get restTimerTitle => 'Rest Timer';

  @override
  String get restTimerRemaining => 'Rest';

  @override
  String get restTimerSkip => 'Skip';

  @override
  String get restTimerDoneTitle => 'Rest finished!';

  @override
  String get restTimerDoneBody => 'Time for your next set. Let\'s go!';

  @override
  String get restTimerMinus15 => '-15s';

  @override
  String get restTimerPlus15 => '+15s';

  @override
  String get restTimerTapToExpand => 'Tap to expand';

  @override
  String get progressTitle => 'Progress';

  @override
  String get progressComingPhase2 => 'Charts & PR tracking arrive in Phase 2!';

  @override
  String get progressWorkoutsTotal => 'Total workouts';

  @override
  String get progressRecentWorkouts => 'Recent Workouts';

  @override
  String get progressNoWorkouts =>
      'Finish your first workout to see history here.';

  @override
  String progressSetsCount(int count) {
    return '$count sets';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsArabic => 'العربية (مصري)';

  @override
  String get settingsEnglish => 'English';

  @override
  String get settingsRestDefault => 'Default Rest Timer';

  @override
  String settingsSecondsShort(int s) {
    return '${s}s';
  }

  @override
  String get settingsBackupSection => 'Backup & Restore';

  @override
  String get settingsExportBackup => 'Export Backup';

  @override
  String get settingsExportSubtitle =>
      'Save or share a JSON copy of all your data';

  @override
  String get settingsImportBackup => 'Import Backup';

  @override
  String get settingsImportSubtitle =>
      'Restore from a saved backup file (preview first)';

  @override
  String get settingsWeeklyReminder => 'Weekly Backup Reminder';

  @override
  String get settingsWeeklyReminderSub => 'Local notification every 7 days';

  @override
  String settingsLastBackup(String date) {
    return 'Last backup: $date';
  }

  @override
  String get settingsNeverBackedUp => 'Never backed up yet';

  @override
  String get settingsLibrarySection => 'Exercises & Tools';

  @override
  String get settingsManageExercises => 'Exercise Library';

  @override
  String get settingsManageExercisesSub => 'Add, edit, notes & rest timers';

  @override
  String get settingsAboutSection => 'About';

  @override
  String get settingsOfflineBadge => '100% Offline • Stored locally in SQLite';

  @override
  String get backupImportTitle => 'Import Backup Preview';

  @override
  String backupImportDate(String date) {
    return 'Backup date: $date';
  }

  @override
  String get backupImportWarning =>
      'Nothing will be overwritten unless you choose Replace.';

  @override
  String get backupStatsLabel => 'Backup file';

  @override
  String get backupCurrentLabel => 'Current data';

  @override
  String get backupWorkouts => 'Workouts';

  @override
  String get backupSets => 'Sets';

  @override
  String get backupTemplates => 'Routines';

  @override
  String get backupExercises => 'Exercises';

  @override
  String get backupBodyWeights => 'Body weights';

  @override
  String get backupMerge => 'Merge';

  @override
  String get backupReplace => 'Replace All';

  @override
  String get backupReplaceConfirmTitle => 'Replace all local data?';

  @override
  String get backupReplaceConfirmBody =>
      'This deletes your current data and replaces it with the backup file. Are you sure?';

  @override
  String get backupExportSuccess => 'Backup exported!';

  @override
  String get backupImportSuccess => 'Backup imported!';

  @override
  String backupInvalidFile(String error) {
    return 'Invalid backup file: $error';
  }

  @override
  String get backupReminderNotifTitle => 'Weekly backup reminder';

  @override
  String get backupReminderNotifBody =>
      'Export a backup copy of your Hadeed workouts to keep them safe.';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get confirm => 'Confirm';

  @override
  String get ok => 'OK';

  @override
  String get kg => 'kg';
}
