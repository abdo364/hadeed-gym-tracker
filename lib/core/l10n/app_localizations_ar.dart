// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'حديد';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navTemplates => 'الجداول';

  @override
  String get navProgress => 'التقدّم';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get homeGreeting => 'جاهز للحديد النهاردة؟';

  @override
  String get homeStartEmpty => 'ابدأ تمرين فاضي';

  @override
  String get homeResumeWorkout => 'كمّل التمرين';

  @override
  String get homeActiveSince => 'شغّال دلوقتي';

  @override
  String get homeWorkoutsThisWeek => 'الأسبوع ده';

  @override
  String get homeYourRoutines => 'جداولك';

  @override
  String get homeSeeAll => 'عرض الكل';

  @override
  String get homeNoRoutines => 'لسه مفيش جداول. اعمل أول جدول ليك!';

  @override
  String get homeBackupReminderTitle => 'وقت النسخة الاحتياطية';

  @override
  String get homeBackupReminderBody =>
      'حافظ على تمارينك — احفظ نسخة احتياطية دلوقتي.';

  @override
  String get homeBackupNow => 'احفظ دلوقتي';

  @override
  String homeExercisesCount(int count) {
    return '$count تمارين';
  }

  @override
  String get routinesTitle => 'جداول التمرين';

  @override
  String get routinesNew => 'جدول جديد';

  @override
  String get routinesEdit => 'تعديل الجدول';

  @override
  String get routinesNameHint => 'اسم الجدول (مثلاً: دفع، سحب، رجل)';

  @override
  String get routinesAddExercise => 'ضيف تمرين';

  @override
  String get routinesStart => 'ابدأ';

  @override
  String get routinesSave => 'حفظ الجدول';

  @override
  String get routinesDelete => 'مسح';

  @override
  String routinesDeleteConfirm(String name) {
    return 'تمسح \"$name\"؟ سجل تمارينك القديمة مش هيتأثر.';
  }

  @override
  String get routinesTargetSets => 'مجموعات';

  @override
  String get routinesTargetReps => 'عدّات';

  @override
  String get routinesRestSeconds => 'راحة (ث)';

  @override
  String get routinesEmpty => 'دوس + عشان تعمل أول جدول تمرين.';

  @override
  String get routinesNameRequired => 'اكتب اسم للجدول الأول';

  @override
  String get exercisesTitle => 'مكتبة التمارين';

  @override
  String get exercisesSearchHint => 'دوّر على تمرين...';

  @override
  String get exercisesNew => 'تمرين جديد';

  @override
  String get exercisesEdit => 'تعديل التمرين';

  @override
  String get exercisesNameAr => 'الاسم (عربي)';

  @override
  String get exercisesNameEn => 'الاسم (إنجليزي)';

  @override
  String get exercisesMuscleGroup => 'العضلة';

  @override
  String get exercisesEquipment => 'نوع الأداة';

  @override
  String get exercisesDefaultRest => 'وقت الراحة الافتراضي (ثانية)';

  @override
  String get exercisesNote => 'ملاحظة ثابتة للتمرين';

  @override
  String get exercisesNoteHint => 'مثلاً: الكرسي على 4، قبضة واسعة...';

  @override
  String exercisesDeleteConfirm(String name) {
    return 'تمسح \"$name\"؟ السجلات القديمة هتفضل محفوظة.';
  }

  @override
  String get exercisesAll => 'الكل';

  @override
  String get exercisesPerHand => 'لليد الواحدة';

  @override
  String get exercisesBodyweightHint => 'وزن إضافي (0 = وزن الجسم)';

  @override
  String get exercisesTimeSeconds => 'ث';

  @override
  String get exercisesNameRequired => 'اكتب اسم واحد على الأقل';

  @override
  String get exercisesEmpty => 'مفيش تمارين مطابقة للبحث';

  @override
  String get exercisesCustomBadge => 'مخصّص';

  @override
  String get muscleChest => 'صدر';

  @override
  String get muscleBack => 'ضهر';

  @override
  String get muscleShoulders => 'كتف';

  @override
  String get muscleLegs => 'رجل';

  @override
  String get muscleArms => 'ذراع';

  @override
  String get muscleCore => 'بطن';

  @override
  String get equipBarbell => 'بار';

  @override
  String get equipDumbbell => 'دمبل (لليد الواحدة)';

  @override
  String get equipBodyweight => 'وزن الجسم';

  @override
  String get equipTime => 'بالوقت';

  @override
  String get workoutDefaultName => 'تمرين سريع';

  @override
  String get workoutFinish => 'إنهاء';

  @override
  String get workoutDiscard => 'إلغاء التمرين';

  @override
  String get workoutDiscardConfirm =>
      'تلغي التمرين ده؟ المجموعات اللي مش محفوظة هتروح.';

  @override
  String get workoutAddExercise => 'ضيف تمرين';

  @override
  String get workoutAddSet => 'مجموعة +';

  @override
  String get workoutSet => '#';

  @override
  String get workoutWeightKg => 'كجم';

  @override
  String get workoutReps => 'عدّات';

  @override
  String get workoutSeconds => 'ث';

  @override
  String workoutLastTime(String summary) {
    return 'آخر مرة: $summary';
  }

  @override
  String get workoutNoLastTime => 'أول مرة تسجّل التمرين ده';

  @override
  String get workoutWarmup => 'تسخين';

  @override
  String get workoutDrop => 'دروب';

  @override
  String get workoutWorking => 'أساسية';

  @override
  String get workoutSetDeleted => 'اتمسحت المجموعة';

  @override
  String get workoutUndo => 'تراجع';

  @override
  String get workoutRemoveExercise => 'شيل التمرين';

  @override
  String get workoutCompleteEmpty => 'سجّل مجموعة واحدة على الأقل قبل الإنهاء.';

  @override
  String get workoutSaved => 'التمرين اتحفظ!';

  @override
  String workoutSetsDone(int done, int total) {
    return '$done/$total مجموعة';
  }

  @override
  String get summaryTitle => 'عاش يا بطل!';

  @override
  String get summaryDuration => 'المدة';

  @override
  String get summaryVolume => 'الحجم الكلي';

  @override
  String get summarySets => 'المجموعات';

  @override
  String get summaryDone => 'تمام';

  @override
  String get summaryNewPrs => 'PRs جديدة';

  @override
  String get restTimerTitle => 'مؤقت الراحة';

  @override
  String get restTimerRemaining => 'راحة';

  @override
  String get restTimerSkip => 'تخطي';

  @override
  String get restTimerDoneTitle => 'الراحة خلصت!';

  @override
  String get restTimerDoneBody => 'يلا المجموعة الجاية! شد حيلك 💪';

  @override
  String get restTimerMinus15 => '-15ث';

  @override
  String get restTimerPlus15 => '+15ث';

  @override
  String get restTimerTapToExpand => 'دوس للتكبير';

  @override
  String get progressTitle => 'التقدّم';

  @override
  String get progressComingPhase2 =>
      'الرسوم البيانية والـ PRs جاية في المرحلة التانية!';

  @override
  String get progressWorkoutsTotal => 'إجمالي التمارين';

  @override
  String get progressRecentWorkouts => 'آخر التمارين';

  @override
  String get progressNoWorkouts => 'خلّص أول تمرين ليك عشان يظهر هنا.';

  @override
  String progressSetsCount(int count) {
    return '$count مجموعة';
  }

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get settingsArabic => 'العربية (مصري)';

  @override
  String get settingsEnglish => 'English';

  @override
  String get settingsRestDefault => 'مؤقت الراحة الافتراضي';

  @override
  String settingsSecondsShort(int s) {
    return '$sث';
  }

  @override
  String get settingsBackupSection => 'النسخ الاحتياطي والاستعادة';

  @override
  String get settingsExportBackup => 'تصدير نسخة احتياطية';

  @override
  String get settingsExportSubtitle => 'احفظ أو شارك ملف JSON لكل بياناتك';

  @override
  String get settingsImportBackup => 'استيراد نسخة احتياطية';

  @override
  String get settingsImportSubtitle =>
      'استرجع بياناتك من ملف محفوظ (مع معاينة قبل التنفيذ)';

  @override
  String get settingsWeeklyReminder => 'تذكير أسبوعي بالنسخ الاحتياطي';

  @override
  String get settingsWeeklyReminderSub => 'إشعار محلي كل 7 أيام';

  @override
  String settingsLastBackup(String date) {
    return 'آخر نسخة احتياطية: $date';
  }

  @override
  String get settingsNeverBackedUp => 'لسه ما عملتش نسخة احتياطية';

  @override
  String get settingsLibrarySection => 'التمارين والأدوات';

  @override
  String get settingsManageExercises => 'مكتبة التمارين';

  @override
  String get settingsManageExercisesSub => 'إضافة وتعديل وملاحظات وأوقات راحة';

  @override
  String get settingsAboutSection => 'عن التطبيق';

  @override
  String get settingsOfflineBadge =>
      'أوفلاين 100% • بياناتك محفوظة محلياً (SQLite)';

  @override
  String get backupImportTitle => 'معاينة استيراد النسخة الاحتياطية';

  @override
  String backupImportDate(String date) {
    return 'تاريخ النسخة: $date';
  }

  @override
  String get backupImportWarning =>
      'مش هيتمسح أي حاجة إلا لو اخترت استبدال الكل.';

  @override
  String get backupStatsLabel => 'ملف النسخة';

  @override
  String get backupCurrentLabel => 'بياناتك الحالية';

  @override
  String get backupWorkouts => 'تمارين';

  @override
  String get backupSets => 'مجموعات';

  @override
  String get backupTemplates => 'جداول';

  @override
  String get backupExercises => 'أنواع تمارين';

  @override
  String get backupBodyWeights => 'قياسات وزن';

  @override
  String get backupMerge => 'دمج';

  @override
  String get backupReplace => 'استبدال الكل';

  @override
  String get backupReplaceConfirmTitle => 'استبدال كل البيانات؟';

  @override
  String get backupReplaceConfirmBody =>
      'الاختيار ده هيمسح بياناتك الحالية ويحط مكانها بيانات الملف. متأكد؟';

  @override
  String get backupExportSuccess => 'تم تصدير النسخة الاحتياطية!';

  @override
  String get backupImportSuccess => 'تم استيراد البيانات بنجاح!';

  @override
  String backupInvalidFile(String error) {
    return 'ملف النسخة مش سليم: $error';
  }

  @override
  String get backupReminderNotifTitle => 'تذكير النسخة الاحتياطية الأسبوعية';

  @override
  String get backupReminderNotifBody =>
      'اعمل نسخة احتياطية لتمارينك في حديد عشان تحافظ على بياناتك.';

  @override
  String get cancel => 'إلغاء';

  @override
  String get save => 'حفظ';

  @override
  String get delete => 'مسح';

  @override
  String get edit => 'تعديل';

  @override
  String get confirm => 'تأكيد';

  @override
  String get ok => 'تمام';

  @override
  String get kg => 'كجم';
}
