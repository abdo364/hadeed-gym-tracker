import 'dart:ui';

import '../../core/l10n/app_localizations.dart';

enum MuscleGroup {
  chest('chest'),
  back('back'),
  shoulders('shoulders'),
  legs('legs'),
  arms('arms'),
  core('core');

  const MuscleGroup(this.code);
  final String code;

  static MuscleGroup fromCode(String code) {
    return MuscleGroup.values.firstWhere(
      (e) => e.code == code,
      orElse: () => MuscleGroup.chest,
    );
  }

  String label(AppLocalizations l10n) {
    switch (this) {
      case MuscleGroup.chest:
        return l10n.muscleChest;
      case MuscleGroup.back:
        return l10n.muscleBack;
      case MuscleGroup.shoulders:
        return l10n.muscleShoulders;
      case MuscleGroup.legs:
        return l10n.muscleLegs;
      case MuscleGroup.arms:
        return l10n.muscleArms;
      case MuscleGroup.core:
        return l10n.muscleCore;
    }
  }
}

enum EquipmentType {
  barbell('barbell'),
  dumbbell('dumbbell'),
  bodyweight('bodyweight'),
  time('time');

  const EquipmentType(this.code);
  final String code;

  static EquipmentType fromCode(String code) {
    return EquipmentType.values.firstWhere(
      (e) => e.code == code,
      orElse: () => EquipmentType.barbell,
    );
  }

  String label(AppLocalizations l10n) {
    switch (this) {
      case EquipmentType.barbell:
        return l10n.equipBarbell;
      case EquipmentType.dumbbell:
        return l10n.equipDumbbell;
      case EquipmentType.bodyweight:
        return l10n.equipBodyweight;
      case EquipmentType.time:
        return l10n.equipTime;
    }
  }
}

enum SetType {
  working('working'),
  warmup('warmup'),
  drop('drop');

  const SetType(this.code);
  final String code;

  static SetType fromCode(String code) {
    return SetType.values.firstWhere(
      (e) => e.code == code,
      orElse: () => SetType.working,
    );
  }

  SetType next() {
    switch (this) {
      case SetType.working:
        return SetType.warmup;
      case SetType.warmup:
        return SetType.drop;
      case SetType.drop:
        return SetType.working;
    }
  }
}

class Exercise {
  const Exercise({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.muscleGroup,
    required this.equipmentType,
    this.note = '',
    this.restSeconds = 90,
    this.isCustom = false,
    this.isArchived = false,
    required this.createdAt,
  });

  final String id;
  final String nameAr;
  final String nameEn;
  final MuscleGroup muscleGroup;
  final EquipmentType equipmentType;
  final String note;
  final int restSeconds;
  final bool isCustom;
  final bool isArchived;
  final DateTime createdAt;

  String localizedName(Locale locale) {
    if (locale.languageCode == 'ar') {
      return nameAr.trim().isNotEmpty ? nameAr : nameEn;
    }
    return nameEn.trim().isNotEmpty ? nameEn : nameAr;
  }

  Exercise copyWith({
    String? id,
    String? nameAr,
    String? nameEn,
    MuscleGroup? muscleGroup,
    EquipmentType? equipmentType,
    String? note,
    int? restSeconds,
    bool? isCustom,
    bool? isArchived,
    DateTime? createdAt,
  }) {
    return Exercise(
      id: id ?? this.id,
      nameAr: nameAr ?? this.nameAr,
      nameEn: nameEn ?? this.nameEn,
      muscleGroup: muscleGroup ?? this.muscleGroup,
      equipmentType: equipmentType ?? this.equipmentType,
      note: note ?? this.note,
      restSeconds: restSeconds ?? this.restSeconds,
      isCustom: isCustom ?? this.isCustom,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name_ar': nameAr,
        'name_en': nameEn,
        'muscle_group': muscleGroup.code,
        'equipment_type': equipmentType.code,
        'note': note,
        'rest_seconds': restSeconds,
        'is_custom': isCustom ? 1 : 0,
        'is_archived': isArchived ? 1 : 0,
        'created_at': createdAt.toUtc().toIso8601String(),
      };

  factory Exercise.fromMap(Map<String, dynamic> map) => Exercise(
        id: map['id'] as String,
        nameAr: (map['name_ar'] as String?) ?? '',
        nameEn: (map['name_en'] as String?) ?? '',
        muscleGroup: MuscleGroup.fromCode(map['muscle_group'] as String),
        equipmentType: EquipmentType.fromCode(map['equipment_type'] as String),
        note: (map['note'] as String?) ?? '',
        restSeconds: (map['rest_seconds'] as num?)?.toInt() ?? 90,
        isCustom: ((map['is_custom'] as num?)?.toInt() ?? 0) == 1,
        isArchived: ((map['is_archived'] as num?)?.toInt() ?? 0) == 1,
        createdAt: DateTime.parse(map['created_at'] as String).toLocal(),
      );
}

class TemplateExercise {
  const TemplateExercise({
    required this.id,
    required this.templateId,
    required this.exerciseId,
    required this.sortOrder,
    this.targetSets = 3,
    this.targetReps = 10,
    this.restSecondsOverride,
  });

  final String id;
  final String templateId;
  final String exerciseId;
  final int sortOrder;
  final int targetSets;
  final int targetReps;
  final int? restSecondsOverride;

  TemplateExercise copyWith({
    String? id,
    String? templateId,
    String? exerciseId,
    int? sortOrder,
    int? targetSets,
    int? targetReps,
    int? restSecondsOverride,
    bool clearRestOverride = false,
  }) {
    return TemplateExercise(
      id: id ?? this.id,
      templateId: templateId ?? this.templateId,
      exerciseId: exerciseId ?? this.exerciseId,
      sortOrder: sortOrder ?? this.sortOrder,
      targetSets: targetSets ?? this.targetSets,
      targetReps: targetReps ?? this.targetReps,
      restSecondsOverride: clearRestOverride
          ? null
          : (restSecondsOverride ?? this.restSecondsOverride),
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'template_id': templateId,
        'exercise_id': exerciseId,
        'sort_order': sortOrder,
        'target_sets': targetSets,
        'target_reps': targetReps,
        'rest_seconds_override': restSecondsOverride,
      };

  factory TemplateExercise.fromMap(Map<String, dynamic> map) =>
      TemplateExercise(
        id: map['id'] as String,
        templateId: map['template_id'] as String,
        exerciseId: map['exercise_id'] as String,
        sortOrder: (map['sort_order'] as num).toInt(),
        targetSets: (map['target_sets'] as num?)?.toInt() ?? 3,
        targetReps: (map['target_reps'] as num?)?.toInt() ?? 10,
        restSecondsOverride: (map['rest_seconds_override'] as num?)?.toInt(),
      );
}

class WorkoutTemplate {
  const WorkoutTemplate({
    required this.id,
    required this.name,
    this.sortOrder = 0,
    required this.createdAt,
    required this.updatedAt,
    this.exercises = const [],
  });

  final String id;
  final String name;
  final int sortOrder;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<TemplateExercise> exercises;

  WorkoutTemplate copyWith({
    String? id,
    String? name,
    int? sortOrder,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<TemplateExercise>? exercises,
  }) {
    return WorkoutTemplate(
      id: id ?? this.id,
      name: name ?? this.name,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      exercises: exercises ?? this.exercises,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'sort_order': sortOrder,
        'created_at': createdAt.toUtc().toIso8601String(),
        'updated_at': updatedAt.toUtc().toIso8601String(),
      };

  factory WorkoutTemplate.fromMap(
    Map<String, dynamic> map, {
    List<TemplateExercise> exercises = const [],
  }) =>
      WorkoutTemplate(
        id: map['id'] as String,
        name: map['name'] as String,
        sortOrder: (map['sort_order'] as num?)?.toInt() ?? 0,
        createdAt: DateTime.parse(map['created_at'] as String).toLocal(),
        updatedAt: DateTime.parse(map['updated_at'] as String).toLocal(),
        exercises: exercises,
      );
}

class Workout {
  const Workout({
    required this.id,
    this.templateId,
    required this.name,
    required this.startedAt,
    this.finishedAt,
    this.durationSeconds = 0,
    this.totalVolume = 0,
    this.notes = '',
  });

  final String id;
  final String? templateId;
  final String name;
  final DateTime startedAt;
  final DateTime? finishedAt;
  final int durationSeconds;
  final double totalVolume;
  final String notes;

  bool get isCompleted => finishedAt != null;

  Workout copyWith({
    String? id,
    String? templateId,
    String? name,
    DateTime? startedAt,
    DateTime? finishedAt,
    int? durationSeconds,
    double? totalVolume,
    String? notes,
  }) {
    return Workout(
      id: id ?? this.id,
      templateId: templateId ?? this.templateId,
      name: name ?? this.name,
      startedAt: startedAt ?? this.startedAt,
      finishedAt: finishedAt ?? this.finishedAt,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      totalVolume: totalVolume ?? this.totalVolume,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'template_id': templateId,
        'name': name,
        'started_at': startedAt.toUtc().toIso8601String(),
        'finished_at': finishedAt?.toUtc().toIso8601String(),
        'duration_seconds': durationSeconds,
        'total_volume': totalVolume,
        'notes': notes,
      };

  factory Workout.fromMap(Map<String, dynamic> map) => Workout(
        id: map['id'] as String,
        templateId: map['template_id'] as String?,
        name: map['name'] as String,
        startedAt: DateTime.parse(map['started_at'] as String).toLocal(),
        finishedAt: map['finished_at'] != null
            ? DateTime.parse(map['finished_at'] as String).toLocal()
            : null,
        durationSeconds: (map['duration_seconds'] as num?)?.toInt() ?? 0,
        totalVolume: (map['total_volume'] as num?)?.toDouble() ?? 0,
        notes: (map['notes'] as String?) ?? '',
      );
}

class WorkoutSet {
  const WorkoutSet({
    required this.id,
    required this.workoutId,
    required this.exerciseId,
    required this.setOrder,
    required this.weight,
    required this.reps,
    this.durationSeconds = 0,
    this.setType = SetType.working,
    this.isCompleted = false,
    this.isPrWeight = false,
    this.isPrReps = false,
    this.isPr1rm = false,
    this.completedAt,
  });

  final String id;
  final String workoutId;
  final String exerciseId;
  final int setOrder;
  final double weight;
  final int reps;
  final int durationSeconds;
  final SetType setType;
  final bool isCompleted;
  final bool isPrWeight;
  final bool isPrReps;
  final bool isPr1rm;
  final DateTime? completedAt;

  bool get hasAnyPr => isPrWeight || isPrReps || isPr1rm;

  WorkoutSet copyWith({
    String? id,
    String? workoutId,
    String? exerciseId,
    int? setOrder,
    double? weight,
    int? reps,
    int? durationSeconds,
    SetType? setType,
    bool? isCompleted,
    bool? isPrWeight,
    bool? isPrReps,
    bool? isPr1rm,
    DateTime? completedAt,
    bool clearCompletedAt = false,
  }) {
    return WorkoutSet(
      id: id ?? this.id,
      workoutId: workoutId ?? this.workoutId,
      exerciseId: exerciseId ?? this.exerciseId,
      setOrder: setOrder ?? this.setOrder,
      weight: weight ?? this.weight,
      reps: reps ?? this.reps,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      setType: setType ?? this.setType,
      isCompleted: isCompleted ?? this.isCompleted,
      isPrWeight: isPrWeight ?? this.isPrWeight,
      isPrReps: isPrReps ?? this.isPrReps,
      isPr1rm: isPr1rm ?? this.isPr1rm,
      completedAt:
          clearCompletedAt ? null : (completedAt ?? this.completedAt),
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'workout_id': workoutId,
        'exercise_id': exerciseId,
        'set_order': setOrder,
        'weight': weight,
        'reps': reps,
        'duration_seconds': durationSeconds,
        'set_type': setType.code,
        'is_completed': isCompleted ? 1 : 0,
        'is_pr_weight': isPrWeight ? 1 : 0,
        'is_pr_reps': isPrReps ? 1 : 0,
        'is_pr_1rm': isPr1rm ? 1 : 0,
        'completed_at': completedAt?.toUtc().toIso8601String(),
      };

  factory WorkoutSet.fromMap(Map<String, dynamic> map) => WorkoutSet(
        id: map['id'] as String,
        workoutId: map['workout_id'] as String,
        exerciseId: map['exercise_id'] as String,
        setOrder: (map['set_order'] as num).toInt(),
        weight: (map['weight'] as num?)?.toDouble() ?? 0,
        reps: (map['reps'] as num?)?.toInt() ?? 0,
        durationSeconds: (map['duration_seconds'] as num?)?.toInt() ?? 0,
        setType: SetType.fromCode((map['set_type'] as String?) ?? 'working'),
        isCompleted: ((map['is_completed'] as num?)?.toInt() ?? 0) == 1,
        isPrWeight: ((map['is_pr_weight'] as num?)?.toInt() ?? 0) == 1,
        isPrReps: ((map['is_pr_reps'] as num?)?.toInt() ?? 0) == 1,
        isPr1rm: ((map['is_pr_1rm'] as num?)?.toInt() ?? 0) == 1,
        completedAt: map['completed_at'] != null
            ? DateTime.parse(map['completed_at'] as String).toLocal()
            : null,
      );
}

class BodyWeightEntry {
  const BodyWeightEntry({
    required this.id,
    required this.weightKg,
    required this.measuredAt,
    this.note = '',
  });

  final String id;
  final double weightKg;
  final DateTime measuredAt;
  final String note;

  Map<String, dynamic> toMap() => {
        'id': id,
        'weight_kg': weightKg,
        'measured_at': measuredAt.toUtc().toIso8601String(),
        'note': note,
      };

  factory BodyWeightEntry.fromMap(Map<String, dynamic> map) => BodyWeightEntry(
        id: map['id'] as String,
        weightKg: (map['weight_kg'] as num).toDouble(),
        measuredAt: DateTime.parse(map['measured_at'] as String).toLocal(),
        note: (map['note'] as String?) ?? '',
      );
}

/// Format weight neatly: 60.0 -> "60", 62.5 -> "62.5".
String formatWeight(double value) {
  if (value == value.roundToDouble()) {
    return value.round().toString();
  }
  return value.toStringAsFixed(1);
}

/// Format seconds as mm:ss.
String formatTimer(int totalSeconds) {
  final clamped = totalSeconds < 0 ? 0 : totalSeconds;
  final mins = clamped ~/ 60;
  final secs = clamped % 60;
  return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
}

/// Format duration as e.g. "42m" or "1h 12m".
String formatDurationShort(int totalSeconds) {
  final clamped = totalSeconds < 0 ? 0 : totalSeconds;
  final h = clamped ~/ 3600;
  final m = (clamped % 3600) ~/ 60;
  if (h > 0) return '${h}h ${m}m';
  if (m > 0) return '${m}m';
  return '${clamped}s';
}
