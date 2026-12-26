import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_colors.dart';
import '../../core/haptics/haptics.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/providers/app_providers.dart';
import '../../domain/models/models.dart';
import '../exercises/exercise_picker_sheet.dart';
import 'rest_timer_bar.dart';

class _ExerciseBlock {
  _ExerciseBlock({
    required this.exercise,
    required this.sets,
    required this.lastSessionSets,
    required this.restSeconds,
  });

  Exercise exercise;
  List<WorkoutSet> sets;
  List<WorkoutSet> lastSessionSets;
  int restSeconds;
}

class WorkoutLoggerScreen extends ConsumerStatefulWidget {
  const WorkoutLoggerScreen({
    super.key,
    this.template,
    this.resumeWorkout,
  });

  final WorkoutTemplate? template;
  final Workout? resumeWorkout;

  @override
  ConsumerState<WorkoutLoggerScreen> createState() =>
      _WorkoutLoggerScreenState();
}

class _WorkoutLoggerScreenState extends ConsumerState<WorkoutLoggerScreen>
    with WidgetsBindingObserver {
  static const _uuid = Uuid();

  Workout? _workout;
  final List<_ExerciseBlock> _blocks = [];
  bool _loading = true;
  Timer? _elapsedTicker;
  int _elapsedSeconds = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initWorkout();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _elapsedTicker?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(restTimerProvider.notifier).syncWithClock();
      _updateElapsed();
    }
  }

  void _updateElapsed() {
    final w = _workout;
    if (w == null || !mounted) return;
    setState(() {
      _elapsedSeconds = DateTime.now().difference(w.startedAt).inSeconds;
    });
  }

  Future<void> _initWorkout() async {
    final repo = await ref.read(repositoryProvider.future);
    final allExercises = await repo.getExercises(includeArchived: true);
    final exMap = {for (final e in allExercises) e.id: e};

    Workout workout;
    if (widget.resumeWorkout != null) {
      workout = widget.resumeWorkout!;
      final existingSets = await repo.getSetsForWorkout(workout.id);
      final grouped = <String, List<WorkoutSet>>{};
      final order = <String>[];
      for (final s in existingSets) {
        if (!grouped.containsKey(s.exerciseId)) {
          order.add(s.exerciseId);
          grouped[s.exerciseId] = [];
        }
        grouped[s.exerciseId]!.add(s);
      }
      for (final exId in order) {
        final ex = exMap[exId];
        if (ex == null) continue;
        final last = await repo.getLastSessionSets(
          exId,
          excludeWorkoutId: workout.id,
        );
        _blocks.add(
          _ExerciseBlock(
            exercise: ex,
            sets: grouped[exId]!,
            lastSessionSets: last,
            restSeconds: ex.restSeconds,
          ),
        );
      }
    } else {
      final l10nName = widget.template?.name ??
          (ref.read(localeProvider).languageCode == 'ar'
              ? 'تمرين سريع'
              : 'Quick Workout');
      workout = Workout(
        id: 'w_${_uuid.v4()}',
        templateId: widget.template?.id,
        name: l10nName,
        startedAt: DateTime.now(),
      );
      await repo.createWorkout(workout);

      if (widget.template != null) {
        for (final te in widget.template!.exercises) {
          final ex = exMap[te.exerciseId];
          if (ex == null) continue;
          final last = await repo.getLastSessionSets(
            ex.id,
            excludeWorkoutId: workout.id,
          );
          final sets = <WorkoutSet>[];
          for (var i = 0; i < te.targetSets; i++) {
            final prefill = i < last.length
                ? last[i]
                : (last.isNotEmpty ? last.last : null);
            final ws = WorkoutSet(
              id: 's_${_uuid.v4()}',
              workoutId: workout.id,
              exerciseId: ex.id,
              setOrder: i,
              weight: prefill?.weight ?? 0,
              reps: prefill?.reps ?? te.targetReps,
              durationSeconds: ex.equipmentType == EquipmentType.time
                  ? (prefill?.durationSeconds ?? te.targetReps)
                  : 0,
            );
            sets.add(ws);
            await repo.upsertSet(ws);
          }
          _blocks.add(
            _ExerciseBlock(
              exercise: ex,
              sets: sets,
              lastSessionSets: last,
              restSeconds: te.restSecondsOverride ?? ex.restSeconds,
            ),
          );
        }
      }
    }

    _workout = workout;
    _elapsedSeconds = DateTime.now().difference(workout.startedAt).inSeconds;
    _elapsedTicker = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _updateElapsed(),
    );
    ref.invalidate(activeWorkoutProvider);

    if (mounted) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);

    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _workout!.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            Text(
              formatTimer(_elapsedSeconds),
              style: const TextStyle(
                color: AppColors.lime,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: l10n.workoutDiscard,
            icon: const Icon(Icons.close_rounded, color: AppColors.danger),
            onPressed: _confirmDiscard,
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.lime,
                foregroundColor: AppColors.background,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                minimumSize: const Size(0, 40),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: _finishWorkout,
              child: Text(
                l10n.workoutFinish,
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 32),
              children: [
                ..._blocks.asMap().entries.map(
                      (entry) => Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: _buildExerciseCard(
                          entry.key,
                          entry.value,
                          l10n,
                          locale,
                        ),
                      ),
                    ),
                const SizedBox(height: 6),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 54),
                    side: const BorderSide(color: AppColors.lime),
                    foregroundColor: AppColors.lime,
                  ),
                  onPressed: _addExercise,
                  icon: const Icon(Icons.add_rounded),
                  label: Text(l10n.workoutAddExercise),
                ),
              ],
            ),
          ),
          const RestTimerBar(),
        ],
      ),
    );
  }

  Widget _buildExerciseCard(
    int blockIndex,
    _ExerciseBlock block,
    AppLocalizations l10n,
    Locale locale,
  ) {
    final ex = block.exercise;
    final isTime = ex.equipmentType == EquipmentType.time;
    final isDumbbell = ex.equipmentType == EquipmentType.dumbbell;
    final lastSummary = _formatLastSession(block.lastSessionSets, isTime);

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ex.localizedName(locale),
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        lastSummary != null
                            ? l10n.workoutLastTime(lastSummary)
                            : l10n.workoutNoLastTime,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
                InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => _editRestSeconds(blockIndex),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.timer_outlined,
                            size: 14, color: AppColors.lime),
                        const SizedBox(width: 4),
                        Text(
                          '${block.restSeconds}s',
                          style: const TextStyle(
                            color: AppColors.lime,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_horiz_rounded,
                      color: AppColors.textMuted),
                  onSelected: (val) async {
                    if (val == 'note') {
                      await _editExerciseNote(blockIndex);
                    } else if (val == 'remove') {
                      await _removeBlock(blockIndex);
                    }
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: 'note',
                      child: Text(l10n.exercisesNote),
                    ),
                    PopupMenuItem(
                      value: 'remove',
                      child: Text(
                        l10n.workoutRemoveExercise,
                        style: const TextStyle(color: AppColors.danger),
                      ),
                    ),
                  ],
                ),
              ],
            ),

            // Equipment hint / Persistent note
            if (isDumbbell || ex.note.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  if (isDumbbell)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        l10n.exercisesPerHand,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  if (ex.note.isNotEmpty)
                    GestureDetector(
                      onTap: () => _editExerciseNote(blockIndex),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.goldMuted,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.sticky_note_2_outlined,
                                size: 13, color: AppColors.gold),
                            const SizedBox(width: 4),
                            Text(
                              ex.note,
                              style: const TextStyle(
                                color: AppColors.gold,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ],

            const SizedBox(height: 10),

            // Set rows
            ...block.sets.asMap().entries.map(
                  (entry) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _buildSetRow(
                      blockIndex,
                      entry.key,
                      entry.value,
                      isTime,
                      l10n,
                      locale,
                    ),
                  ),
                ),

            const SizedBox(height: 4),
            SizedBox(
              width: double.infinity,
              child: TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.lime,
                  backgroundColor: AppColors.surfaceElevated,
                  minimumSize: const Size(double.infinity, 44),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => _addSet(blockIndex),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: Text(
                  l10n.workoutAddSet,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSetRow(
    int blockIndex,
    int setIndex,
    WorkoutSet set,
    bool isTime,
    AppLocalizations l10n,
    Locale locale,
  ) {
    final bgColor = set.isCompleted
        ? AppColors.limeMuted
        : AppColors.surfaceElevated;
    final borderColor = set.isCompleted ? AppColors.lime : AppColors.border;

    String badgeText = '${setIndex + 1}';
    Color badgeColor = AppColors.textPrimary;
    Color badgeBg = AppColors.surfaceHighlight;
    if (set.setType == SetType.warmup) {
      badgeText = 'W';
      badgeColor = AppColors.warmup;
      badgeBg = AppColors.warmupMuted;
    } else if (set.setType == SetType.drop) {
      badgeText = 'D';
      badgeColor = AppColors.drop;
      badgeBg = AppColors.dropMuted;
    }

    return Dismissible(
      key: ValueKey(set.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsetsDirectional.only(end: 16),
        decoration: BoxDecoration(
          color: AppColors.dangerMuted,
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Icon(Icons.delete_outline, color: AppColors.danger),
      ),
      onDismissed: (_) => _deleteSet(blockIndex, setIndex),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor, width: set.isCompleted ? 1.4 : 1),
        ),
        child: Row(
          children: [
            // Set number / type toggle (Working -> Warmup -> Drop)
            InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => _cycleSetType(blockIndex, setIndex),
              child: Container(
                width: 34,
                height: 44,
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Text(
                  badgeText,
                  style: TextStyle(
                    color: badgeColor,
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),

            // Weight stepper (±2.5 kg) — hidden for pure time-based exercises
            if (!isTime)
              Expanded(
                flex: 5,
                child: _StepperBox(
                  valueText: formatWeight(set.weight),
                  unit: l10n.workoutWeightKg,
                  onMinus: () =>
                      _updateSetWeight(blockIndex, setIndex, set.weight - 2.5),
                  onPlus: () =>
                      _updateSetWeight(blockIndex, setIndex, set.weight + 2.5),
                  onTapValue: () => _promptNumber(
                    title: l10n.workoutWeightKg,
                    initial: formatWeight(set.weight),
                    decimal: true,
                    onSubmit: (v) =>
                        _updateSetWeight(blockIndex, setIndex, v),
                  ),
                ),
              ),
            if (!isTime) const SizedBox(width: 6),

            // Reps or Seconds stepper (±1 rep / ±5s)
            Expanded(
              flex: isTime ? 8 : 4,
              child: _StepperBox(
                valueText: isTime
                    ? '${set.durationSeconds}'
                    : '${set.reps}',
                unit: isTime ? l10n.workoutSeconds : l10n.workoutReps,
                onMinus: () => isTime
                    ? _updateSetDuration(
                        blockIndex, setIndex, set.durationSeconds - 5)
                    : _updateSetReps(blockIndex, setIndex, set.reps - 1),
                onPlus: () => isTime
                    ? _updateSetDuration(
                        blockIndex, setIndex, set.durationSeconds + 5)
                    : _updateSetReps(blockIndex, setIndex, set.reps + 1),
                onTapValue: () => _promptNumber(
                  title: isTime ? l10n.workoutSeconds : l10n.workoutReps,
                  initial: isTime
                      ? '${set.durationSeconds}'
                      : '${set.reps}',
                  decimal: false,
                  onSubmit: (v) => isTime
                      ? _updateSetDuration(blockIndex, setIndex, v.round())
                      : _updateSetReps(blockIndex, setIndex, v.round()),
                ),
              ),
            ),
            const SizedBox(width: 6),

            // One-tap confirm ✓
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => _toggleComplete(blockIndex, setIndex, l10n, locale),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: set.isCompleted
                      ? AppColors.lime
                      : AppColors.surfaceHighlight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.check_rounded,
                  size: 28,
                  color: set.isCompleted
                      ? AppColors.background
                      : AppColors.textMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String? _formatLastSession(List<WorkoutSet> sets, bool isTime) {
    if (sets.isEmpty) return null;
    final sep = ref.read(localeProvider).languageCode == 'ar' ? '، ' : ', ';
    return sets.map((s) {
      if (isTime) return '${s.durationSeconds}s';
      return '${formatWeight(s.weight)}×${s.reps}';
    }).join(sep);
  }

  Future<void> _updateSetWeight(int bi, int si, double weight) async {
    final next = weight < 0 ? 0.0 : weight;
    AppHaptics.tap();
    final updated = _blocks[bi].sets[si].copyWith(weight: next);
    setState(() => _blocks[bi].sets[si] = updated);
    final repo = await ref.read(repositoryProvider.future);
    await repo.upsertSet(updated);
  }

  Future<void> _updateSetReps(int bi, int si, int reps) async {
    final next = reps < 0 ? 0 : reps;
    AppHaptics.tap();
    final updated = _blocks[bi].sets[si].copyWith(reps: next);
    setState(() => _blocks[bi].sets[si] = updated);
    final repo = await ref.read(repositoryProvider.future);
    await repo.upsertSet(updated);
  }

  Future<void> _updateSetDuration(int bi, int si, int sec) async {
    final next = sec < 0 ? 0 : sec;
    AppHaptics.tap();
    final updated = _blocks[bi].sets[si].copyWith(durationSeconds: next);
    setState(() => _blocks[bi].sets[si] = updated);
    final repo = await ref.read(repositoryProvider.future);
    await repo.upsertSet(updated);
  }

  Future<void> _cycleSetType(int bi, int si) async {
    AppHaptics.tap();
    final current = _blocks[bi].sets[si];
    final updated = current.copyWith(setType: current.setType.next());
    setState(() => _blocks[bi].sets[si] = updated);
    final repo = await ref.read(repositoryProvider.future);
    await repo.upsertSet(updated);
  }

  Future<void> _toggleComplete(
    int bi,
    int si,
    AppLocalizations l10n,
    Locale locale,
  ) async {
    final block = _blocks[bi];
    final current = block.sets[si];
    final completing = !current.isCompleted;
    final updated = current.copyWith(
      isCompleted: completing,
      completedAt: completing ? DateTime.now() : null,
      clearCompletedAt: !completing,
    );
    setState(() => block.sets[si] = updated);

    final repo = await ref.read(repositoryProvider.future);
    await repo.upsertSet(updated);

    if (completing) {
      AppHaptics.confirmSet();
      await ref.read(restTimerProvider.notifier).start(
            seconds: block.restSeconds,
            exerciseName: block.exercise.localizedName(locale),
            doneTitle: l10n.restTimerDoneTitle,
            doneBody: l10n.restTimerDoneBody,
            ongoingTitle: l10n.restTimerTitle,
          );
    } else {
      AppHaptics.tap();
    }
  }

  Future<void> _addSet(int bi) async {
    AppHaptics.tap();
    final block = _blocks[bi];
    final last = block.sets.isNotEmpty
        ? block.sets.last
        : (block.lastSessionSets.isNotEmpty ? block.lastSessionSets.last : null);
    final ws = WorkoutSet(
      id: 's_${_uuid.v4()}',
      workoutId: _workout!.id,
      exerciseId: block.exercise.id,
      setOrder: block.sets.length,
      weight: last?.weight ?? 0,
      reps: last?.reps ?? 10,
      durationSeconds: block.exercise.equipmentType == EquipmentType.time
          ? (last?.durationSeconds ?? 45)
          : 0,
    );
    setState(() => block.sets.add(ws));
    final repo = await ref.read(repositoryProvider.future);
    await repo.upsertSet(ws);
  }

  Future<void> _deleteSet(int bi, int si) async {
    final l10n = AppLocalizations.of(context);
    final removed = _blocks[bi].sets.removeAt(si);
    setState(() {});
    final repo = await ref.read(repositoryProvider.future);
    await repo.deleteSet(removed.id);

    if (!mounted) return;
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.workoutSetDeleted),
        action: SnackBarAction(
          label: l10n.workoutUndo,
          onPressed: () async {
            final targetIndex = si.clamp(0, _blocks[bi].sets.length);
            setState(() => _blocks[bi].sets.insert(targetIndex, removed));
            await repo.upsertSet(removed);
          },
        ),
      ),
    );
  }

  Future<void> _addExercise() async {
    final picked = await showExercisePickerSheet(context);
    if (picked == null) return;
    final repo = await ref.read(repositoryProvider.future);
    final last = await repo.getLastSessionSets(
      picked.id,
      excludeWorkoutId: _workout!.id,
    );
    final defaultSets = last.isNotEmpty ? last.length : 3;
    final sets = <WorkoutSet>[];
    for (var i = 0; i < defaultSets; i++) {
      final prefill = i < last.length ? last[i] : null;
      final ws = WorkoutSet(
        id: 's_${_uuid.v4()}',
        workoutId: _workout!.id,
        exerciseId: picked.id,
        setOrder: i,
        weight: prefill?.weight ?? 0,
        reps: prefill?.reps ?? 10,
        durationSeconds: picked.equipmentType == EquipmentType.time
            ? (prefill?.durationSeconds ?? 45)
            : 0,
      );
      sets.add(ws);
      await repo.upsertSet(ws);
    }
    setState(() {
      _blocks.add(
        _ExerciseBlock(
          exercise: picked,
          sets: sets,
          lastSessionSets: last,
          restSeconds: picked.restSeconds,
        ),
      );
    });
  }

  Future<void> _removeBlock(int bi) async {
    final block = _blocks.removeAt(bi);
    setState(() {});
    final repo = await ref.read(repositoryProvider.future);
    for (final s in block.sets) {
      await repo.deleteSet(s.id);
    }
  }

  Future<void> _editExerciseNote(int bi) async {
    final l10n = AppLocalizations.of(context);
    final block = _blocks[bi];
    final controller = TextEditingController(text: block.exercise.note);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.exercisesNote),
        content: TextField(
          controller: controller,
          maxLines: 3,
          autofocus: true,
          decoration: InputDecoration(hintText: l10n.exercisesNoteHint),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: Text(l10n.save, style: const TextStyle(color: AppColors.lime)),
          ),
        ],
      ),
    );
    if (result != null) {
      await ref
          .read(exercisesProvider.notifier)
          .updateNote(block.exercise.id, result);
      setState(() {
        block.exercise = block.exercise.copyWith(note: result);
      });
    }
  }

  Future<void> _editRestSeconds(int bi) async {
    final l10n = AppLocalizations.of(context);
    final block = _blocks[bi];
    final controller = TextEditingController(text: '${block.restSeconds}');
    final result = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.exercisesDefaultRest),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(suffixText: 's'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(
              ctx,
              (int.tryParse(controller.text.trim()) ?? block.restSeconds)
                  .clamp(15, 600),
            ),
            child: Text(l10n.save, style: const TextStyle(color: AppColors.lime)),
          ),
        ],
      ),
    );
    if (result != null) {
      await ref
          .read(exercisesProvider.notifier)
          .updateRestSeconds(block.exercise.id, result);
      setState(() => block.restSeconds = result);
    }
  }

  Future<void> _promptNumber({
    required String title,
    required String initial,
    required bool decimal,
    required ValueChanged<double> onSubmit,
  }) async {
    final l10n = AppLocalizations.of(context);
    final ctrl = TextEditingController(text: initial);
    final value = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: TextInputType.numberWithOptions(decimal: decimal),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
          onSubmitted: (s) {
            final parsed = double.tryParse(s.replaceAll(',', '.'));
            Navigator.pop(ctx, parsed);
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () {
              final parsed =
                  double.tryParse(ctrl.text.trim().replaceAll(',', '.'));
              Navigator.pop(ctx, parsed);
            },
            child: Text(l10n.ok, style: const TextStyle(color: AppColors.lime)),
          ),
        ],
      ),
    );
    if (value != null) onSubmit(value);
  }

  Future<void> _finishWorkout() async {
    final l10n = AppLocalizations.of(context);
    final completedSets =
        _blocks.expand((b) => b.sets).where((s) => s.isCompleted).toList();
    if (completedSets.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.workoutCompleteEmpty)),
      );
      return;
    }

    double totalVolume = 0;
    for (final s in completedSets) {
      if (s.setType != SetType.warmup) {
        totalVolume += s.weight * s.reps;
      }
    }

    final finishedAt = DateTime.now();
    final duration = finishedAt.difference(_workout!.startedAt).inSeconds;
    final repo = await ref.read(repositoryProvider.future);
    await repo.finishWorkout(
      workoutId: _workout!.id,
      finishedAt: finishedAt,
      durationSeconds: duration,
      totalVolume: totalVolume,
    );
    await ref.read(restTimerProvider.notifier).skip();

    ref.invalidate(activeWorkoutProvider);
    ref.invalidate(weeklyWorkoutCountProvider);
    ref.invalidate(recentWorkoutsProvider);

    AppHaptics.prHit();
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.bolt_rounded, color: AppColors.lime, size: 28),
            const SizedBox(width: 8),
            Text(l10n.summaryTitle),
          ],
        ),
        content: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _StatMini(label: l10n.summaryDuration, value: formatDurationShort(duration)),
            _StatMini(label: l10n.summarySets, value: '${completedSets.length}'),
            _StatMini(label: l10n.summaryVolume, value: '${formatWeight(totalVolume)} kg'),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.summaryDone),
          ),
        ],
      ),
    );
    if (mounted) Navigator.pop(context);
  }

  Future<void> _confirmDiscard() async {
    final l10n = AppLocalizations.of(context);
    final discard = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.workoutDiscard),
        content: Text(l10n.workoutDiscardConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              l10n.delete,
              style: const TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
    if (discard == true) {
      final repo = await ref.read(repositoryProvider.future);
      await repo.discardWorkout(_workout!.id);
      await ref.read(restTimerProvider.notifier).skip();
      ref.invalidate(activeWorkoutProvider);
      if (mounted) Navigator.pop(context);
    }
  }
}

class _StepperBox extends StatelessWidget {
  const _StepperBox({
    required this.valueText,
    required this.unit,
    required this.onMinus,
    required this.onPlus,
    required this.onTapValue,
  });

  final String valueText;
  final String unit;
  final VoidCallback onMinus;
  final VoidCallback onPlus;
  final VoidCallback onTapValue;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: onMinus,
            borderRadius: BorderRadius.circular(12),
            child: const SizedBox(
              width: 30,
              height: 48,
              child: Icon(Icons.remove, size: 17, color: AppColors.textSecondary),
            ),
          ),
          Expanded(
            child: InkWell(
              onTap: onTapValue,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    valueText,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      height: 1.05,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  Text(
                    unit,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          InkWell(
            onTap: onPlus,
            borderRadius: BorderRadius.circular(12),
            child: const SizedBox(
              width: 30,
              height: 48,
              child: Icon(Icons.add, size: 17, color: AppColors.lime),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatMini extends StatelessWidget {
  const _StatMini({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: AppColors.lime,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
