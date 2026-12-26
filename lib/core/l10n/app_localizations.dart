import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Hadeed'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navTemplates.
  ///
  /// In en, this message translates to:
  /// **'Routines'**
  String get navTemplates;

  /// No description provided for @navProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get navProgress;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Ready to lift?'**
  String get homeGreeting;

  /// No description provided for @homeStartEmpty.
  ///
  /// In en, this message translates to:
  /// **'Start Empty Workout'**
  String get homeStartEmpty;

  /// No description provided for @homeResumeWorkout.
  ///
  /// In en, this message translates to:
  /// **'Resume Workout'**
  String get homeResumeWorkout;

  /// No description provided for @homeActiveSince.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get homeActiveSince;

  /// No description provided for @homeWorkoutsThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get homeWorkoutsThisWeek;

  /// No description provided for @homeYourRoutines.
  ///
  /// In en, this message translates to:
  /// **'Your Routines'**
  String get homeYourRoutines;

  /// No description provided for @homeSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get homeSeeAll;

  /// No description provided for @homeNoRoutines.
  ///
  /// In en, this message translates to:
  /// **'No routines yet. Create your first one!'**
  String get homeNoRoutines;

  /// No description provided for @homeBackupReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Time for a backup'**
  String get homeBackupReminderTitle;

  /// No description provided for @homeBackupReminderBody.
  ///
  /// In en, this message translates to:
  /// **'Keep your workouts safe — export a backup copy.'**
  String get homeBackupReminderBody;

  /// No description provided for @homeBackupNow.
  ///
  /// In en, this message translates to:
  /// **'Backup now'**
  String get homeBackupNow;

  /// No description provided for @homeExercisesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} exercises'**
  String homeExercisesCount(int count);

  /// No description provided for @routinesTitle.
  ///
  /// In en, this message translates to:
  /// **'Workout Routines'**
  String get routinesTitle;

  /// No description provided for @routinesNew.
  ///
  /// In en, this message translates to:
  /// **'New Routine'**
  String get routinesNew;

  /// No description provided for @routinesEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit Routine'**
  String get routinesEdit;

  /// No description provided for @routinesNameHint.
  ///
  /// In en, this message translates to:
  /// **'Routine name (e.g. Push, Pull, Legs)'**
  String get routinesNameHint;

  /// No description provided for @routinesAddExercise.
  ///
  /// In en, this message translates to:
  /// **'Add Exercise'**
  String get routinesAddExercise;

  /// No description provided for @routinesStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get routinesStart;

  /// No description provided for @routinesSave.
  ///
  /// In en, this message translates to:
  /// **'Save Routine'**
  String get routinesSave;

  /// No description provided for @routinesDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get routinesDelete;

  /// No description provided for @routinesDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"? Your past workout history won\'t be affected.'**
  String routinesDeleteConfirm(String name);

  /// No description provided for @routinesTargetSets.
  ///
  /// In en, this message translates to:
  /// **'Sets'**
  String get routinesTargetSets;

  /// No description provided for @routinesTargetReps.
  ///
  /// In en, this message translates to:
  /// **'Reps'**
  String get routinesTargetReps;

  /// No description provided for @routinesRestSeconds.
  ///
  /// In en, this message translates to:
  /// **'Rest (s)'**
  String get routinesRestSeconds;

  /// No description provided for @routinesEmpty.
  ///
  /// In en, this message translates to:
  /// **'Tap + to build your first workout routine.'**
  String get routinesEmpty;

  /// No description provided for @routinesNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a routine name'**
  String get routinesNameRequired;

  /// No description provided for @exercisesTitle.
  ///
  /// In en, this message translates to:
  /// **'Exercise Library'**
  String get exercisesTitle;

  /// No description provided for @exercisesSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search exercises...'**
  String get exercisesSearchHint;

  /// No description provided for @exercisesNew.
  ///
  /// In en, this message translates to:
  /// **'New Exercise'**
  String get exercisesNew;

  /// No description provided for @exercisesEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit Exercise'**
  String get exercisesEdit;

  /// No description provided for @exercisesNameAr.
  ///
  /// In en, this message translates to:
  /// **'Name (Arabic)'**
  String get exercisesNameAr;

  /// No description provided for @exercisesNameEn.
  ///
  /// In en, this message translates to:
  /// **'Name (English)'**
  String get exercisesNameEn;

  /// No description provided for @exercisesMuscleGroup.
  ///
  /// In en, this message translates to:
  /// **'Muscle Group'**
  String get exercisesMuscleGroup;

  /// No description provided for @exercisesEquipment.
  ///
  /// In en, this message translates to:
  /// **'Equipment Type'**
  String get exercisesEquipment;

  /// No description provided for @exercisesDefaultRest.
  ///
  /// In en, this message translates to:
  /// **'Default Rest (seconds)'**
  String get exercisesDefaultRest;

  /// No description provided for @exercisesNote.
  ///
  /// In en, this message translates to:
  /// **'Persistent Note'**
  String get exercisesNote;

  /// No description provided for @exercisesNoteHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Seat on 4, wide grip...'**
  String get exercisesNoteHint;

  /// No description provided for @exercisesDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"? Past logs referencing it will be archived.'**
  String exercisesDeleteConfirm(String name);

  /// No description provided for @exercisesAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get exercisesAll;

  /// No description provided for @exercisesPerHand.
  ///
  /// In en, this message translates to:
  /// **'per hand'**
  String get exercisesPerHand;

  /// No description provided for @exercisesBodyweightHint.
  ///
  /// In en, this message translates to:
  /// **'added weight (0 = BW)'**
  String get exercisesBodyweightHint;

  /// No description provided for @exercisesTimeSeconds.
  ///
  /// In en, this message translates to:
  /// **'sec'**
  String get exercisesTimeSeconds;

  /// No description provided for @exercisesNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter at least one name'**
  String get exercisesNameRequired;

  /// No description provided for @exercisesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No matching exercises'**
  String get exercisesEmpty;

  /// No description provided for @exercisesCustomBadge.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get exercisesCustomBadge;

  /// No description provided for @muscleChest.
  ///
  /// In en, this message translates to:
  /// **'Chest'**
  String get muscleChest;

  /// No description provided for @muscleBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get muscleBack;

  /// No description provided for @muscleShoulders.
  ///
  /// In en, this message translates to:
  /// **'Shoulders'**
  String get muscleShoulders;

  /// No description provided for @muscleLegs.
  ///
  /// In en, this message translates to:
  /// **'Legs'**
  String get muscleLegs;

  /// No description provided for @muscleArms.
  ///
  /// In en, this message translates to:
  /// **'Arms'**
  String get muscleArms;

  /// No description provided for @muscleCore.
  ///
  /// In en, this message translates to:
  /// **'Core'**
  String get muscleCore;

  /// No description provided for @equipBarbell.
  ///
  /// In en, this message translates to:
  /// **'Barbell'**
  String get equipBarbell;

  /// No description provided for @equipDumbbell.
  ///
  /// In en, this message translates to:
  /// **'Dumbbell (per hand)'**
  String get equipDumbbell;

  /// No description provided for @equipBodyweight.
  ///
  /// In en, this message translates to:
  /// **'Bodyweight'**
  String get equipBodyweight;

  /// No description provided for @equipTime.
  ///
  /// In en, this message translates to:
  /// **'Time-based'**
  String get equipTime;

  /// No description provided for @workoutDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Quick Workout'**
  String get workoutDefaultName;

  /// No description provided for @workoutFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get workoutFinish;

  /// No description provided for @workoutDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard Workout'**
  String get workoutDiscard;

  /// No description provided for @workoutDiscardConfirm.
  ///
  /// In en, this message translates to:
  /// **'Discard this workout? Unsaved sets will be lost.'**
  String get workoutDiscardConfirm;

  /// No description provided for @workoutAddExercise.
  ///
  /// In en, this message translates to:
  /// **'Add Exercise'**
  String get workoutAddExercise;

  /// No description provided for @workoutAddSet.
  ///
  /// In en, this message translates to:
  /// **'Add Set'**
  String get workoutAddSet;

  /// No description provided for @workoutSet.
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get workoutSet;

  /// No description provided for @workoutWeightKg.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get workoutWeightKg;

  /// No description provided for @workoutReps.
  ///
  /// In en, this message translates to:
  /// **'Reps'**
  String get workoutReps;

  /// No description provided for @workoutSeconds.
  ///
  /// In en, this message translates to:
  /// **'Sec'**
  String get workoutSeconds;

  /// No description provided for @workoutLastTime.
  ///
  /// In en, this message translates to:
  /// **'Last time: {summary}'**
  String workoutLastTime(String summary);

  /// No description provided for @workoutNoLastTime.
  ///
  /// In en, this message translates to:
  /// **'First time logging this exercise'**
  String get workoutNoLastTime;

  /// No description provided for @workoutWarmup.
  ///
  /// In en, this message translates to:
  /// **'Warm-up'**
  String get workoutWarmup;

  /// No description provided for @workoutDrop.
  ///
  /// In en, this message translates to:
  /// **'Drop'**
  String get workoutDrop;

  /// No description provided for @workoutWorking.
  ///
  /// In en, this message translates to:
  /// **'Working'**
  String get workoutWorking;

  /// No description provided for @workoutSetDeleted.
  ///
  /// In en, this message translates to:
  /// **'Set deleted'**
  String get workoutSetDeleted;

  /// No description provided for @workoutUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get workoutUndo;

  /// No description provided for @workoutRemoveExercise.
  ///
  /// In en, this message translates to:
  /// **'Remove exercise'**
  String get workoutRemoveExercise;

  /// No description provided for @workoutCompleteEmpty.
  ///
  /// In en, this message translates to:
  /// **'Log at least one set before finishing.'**
  String get workoutCompleteEmpty;

  /// No description provided for @workoutSaved.
  ///
  /// In en, this message translates to:
  /// **'Workout saved!'**
  String get workoutSaved;

  /// No description provided for @workoutSetsDone.
  ///
  /// In en, this message translates to:
  /// **'{done}/{total} sets'**
  String workoutSetsDone(int done, int total);

  /// No description provided for @summaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Workout Complete!'**
  String get summaryTitle;

  /// No description provided for @summaryDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get summaryDuration;

  /// No description provided for @summaryVolume.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get summaryVolume;

  /// No description provided for @summarySets.
  ///
  /// In en, this message translates to:
  /// **'Sets'**
  String get summarySets;

  /// No description provided for @summaryDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get summaryDone;

  /// No description provided for @summaryNewPrs.
  ///
  /// In en, this message translates to:
  /// **'New PRs'**
  String get summaryNewPrs;

  /// No description provided for @restTimerTitle.
  ///
  /// In en, this message translates to:
  /// **'Rest Timer'**
  String get restTimerTitle;

  /// No description provided for @restTimerRemaining.
  ///
  /// In en, this message translates to:
  /// **'Rest'**
  String get restTimerRemaining;

  /// No description provided for @restTimerSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get restTimerSkip;

  /// No description provided for @restTimerDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Rest finished!'**
  String get restTimerDoneTitle;

  /// No description provided for @restTimerDoneBody.
  ///
  /// In en, this message translates to:
  /// **'Time for your next set. Let\'s go!'**
  String get restTimerDoneBody;

  /// No description provided for @restTimerMinus15.
  ///
  /// In en, this message translates to:
  /// **'-15s'**
  String get restTimerMinus15;

  /// No description provided for @restTimerPlus15.
  ///
  /// In en, this message translates to:
  /// **'+15s'**
  String get restTimerPlus15;

  /// No description provided for @restTimerTapToExpand.
  ///
  /// In en, this message translates to:
  /// **'Tap to expand'**
  String get restTimerTapToExpand;

  /// No description provided for @progressTitle.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get progressTitle;

  /// No description provided for @progressComingPhase2.
  ///
  /// In en, this message translates to:
  /// **'Charts & PR tracking arrive in Phase 2!'**
  String get progressComingPhase2;

  /// No description provided for @progressWorkoutsTotal.
  ///
  /// In en, this message translates to:
  /// **'Total workouts'**
  String get progressWorkoutsTotal;

  /// No description provided for @progressRecentWorkouts.
  ///
  /// In en, this message translates to:
  /// **'Recent Workouts'**
  String get progressRecentWorkouts;

  /// No description provided for @progressNoWorkouts.
  ///
  /// In en, this message translates to:
  /// **'Finish your first workout to see history here.'**
  String get progressNoWorkouts;

  /// No description provided for @progressSetsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} sets'**
  String progressSetsCount(int count);

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية (مصري)'**
  String get settingsArabic;

  /// No description provided for @settingsEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settingsEnglish;

  /// No description provided for @settingsRestDefault.
  ///
  /// In en, this message translates to:
  /// **'Default Rest Timer'**
  String get settingsRestDefault;

  /// No description provided for @settingsSecondsShort.
  ///
  /// In en, this message translates to:
  /// **'{s}s'**
  String settingsSecondsShort(int s);

  /// No description provided for @settingsBackupSection.
  ///
  /// In en, this message translates to:
  /// **'Backup & Restore'**
  String get settingsBackupSection;

  /// No description provided for @settingsExportBackup.
  ///
  /// In en, this message translates to:
  /// **'Export Backup'**
  String get settingsExportBackup;

  /// No description provided for @settingsExportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Save or share a JSON copy of all your data'**
  String get settingsExportSubtitle;

  /// No description provided for @settingsImportBackup.
  ///
  /// In en, this message translates to:
  /// **'Import Backup'**
  String get settingsImportBackup;

  /// No description provided for @settingsImportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Restore from a saved backup file (preview first)'**
  String get settingsImportSubtitle;

  /// No description provided for @settingsWeeklyReminder.
  ///
  /// In en, this message translates to:
  /// **'Weekly Backup Reminder'**
  String get settingsWeeklyReminder;

  /// No description provided for @settingsWeeklyReminderSub.
  ///
  /// In en, this message translates to:
  /// **'Local notification every 7 days'**
  String get settingsWeeklyReminderSub;

  /// No description provided for @settingsLastBackup.
  ///
  /// In en, this message translates to:
  /// **'Last backup: {date}'**
  String settingsLastBackup(String date);

  /// No description provided for @settingsNeverBackedUp.
  ///
  /// In en, this message translates to:
  /// **'Never backed up yet'**
  String get settingsNeverBackedUp;

  /// No description provided for @settingsLibrarySection.
  ///
  /// In en, this message translates to:
  /// **'Exercises & Tools'**
  String get settingsLibrarySection;

  /// No description provided for @settingsManageExercises.
  ///
  /// In en, this message translates to:
  /// **'Exercise Library'**
  String get settingsManageExercises;

  /// No description provided for @settingsManageExercisesSub.
  ///
  /// In en, this message translates to:
  /// **'Add, edit, notes & rest timers'**
  String get settingsManageExercisesSub;

  /// No description provided for @settingsAboutSection.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAboutSection;

  /// No description provided for @settingsOfflineBadge.
  ///
  /// In en, this message translates to:
  /// **'100% Offline • Stored locally in SQLite'**
  String get settingsOfflineBadge;

  /// No description provided for @backupImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Import Backup Preview'**
  String get backupImportTitle;

  /// No description provided for @backupImportDate.
  ///
  /// In en, this message translates to:
  /// **'Backup date: {date}'**
  String backupImportDate(String date);

  /// No description provided for @backupImportWarning.
  ///
  /// In en, this message translates to:
  /// **'Nothing will be overwritten unless you choose Replace.'**
  String get backupImportWarning;

  /// No description provided for @backupStatsLabel.
  ///
  /// In en, this message translates to:
  /// **'Backup file'**
  String get backupStatsLabel;

  /// No description provided for @backupCurrentLabel.
  ///
  /// In en, this message translates to:
  /// **'Current data'**
  String get backupCurrentLabel;

  /// No description provided for @backupWorkouts.
  ///
  /// In en, this message translates to:
  /// **'Workouts'**
  String get backupWorkouts;

  /// No description provided for @backupSets.
  ///
  /// In en, this message translates to:
  /// **'Sets'**
  String get backupSets;

  /// No description provided for @backupTemplates.
  ///
  /// In en, this message translates to:
  /// **'Routines'**
  String get backupTemplates;

  /// No description provided for @backupExercises.
  ///
  /// In en, this message translates to:
  /// **'Exercises'**
  String get backupExercises;

  /// No description provided for @backupBodyWeights.
  ///
  /// In en, this message translates to:
  /// **'Body weights'**
  String get backupBodyWeights;

  /// No description provided for @backupMerge.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get backupMerge;

  /// No description provided for @backupReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace All'**
  String get backupReplace;

  /// No description provided for @backupReplaceConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace all local data?'**
  String get backupReplaceConfirmTitle;

  /// No description provided for @backupReplaceConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This deletes your current data and replaces it with the backup file. Are you sure?'**
  String get backupReplaceConfirmBody;

  /// No description provided for @backupExportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Backup exported!'**
  String get backupExportSuccess;

  /// No description provided for @backupImportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Backup imported!'**
  String get backupImportSuccess;

  /// No description provided for @backupInvalidFile.
  ///
  /// In en, this message translates to:
  /// **'Invalid backup file: {error}'**
  String backupInvalidFile(String error);

  /// No description provided for @backupReminderNotifTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly backup reminder'**
  String get backupReminderNotifTitle;

  /// No description provided for @backupReminderNotifBody.
  ///
  /// In en, this message translates to:
  /// **'Export a backup copy of your Hadeed workouts to keep them safe.'**
  String get backupReminderNotifBody;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @kg.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get kg;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
