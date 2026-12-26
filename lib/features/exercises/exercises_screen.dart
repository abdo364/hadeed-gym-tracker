import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_colors.dart';
import '../../core/haptics/haptics.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/providers/app_providers.dart';
import '../../domain/models/models.dart';

class ExercisesScreen extends ConsumerStatefulWidget {
  const ExercisesScreen({super.key});

  @override
  ConsumerState<ExercisesScreen> createState() => _ExercisesScreenState();
}

class _ExercisesScreenState extends ConsumerState<ExercisesScreen> {
  final _searchController = TextEditingController();
  MuscleGroup? _selectedMuscle;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final exercisesAsync = ref.watch(exercisesProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.exercisesTitle)),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.lime,
        foregroundColor: AppColors.background,
        onPressed: () => _openExerciseSheet(context),
        icon: const Icon(Icons.add_rounded),
        label: Text(
          l10n.exercisesNew,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: l10n.exercisesSearchHint,
                prefixIcon: const Icon(Icons.search_rounded,
                    color: AppColors.textSecondary),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                      )
                    : null,
              ),
            ),
          ),
          SizedBox(
            height: 42,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _FilterChip(
                  label: l10n.exercisesAll,
                  selected: _selectedMuscle == null,
                  onTap: () => setState(() => _selectedMuscle = null),
                ),
                const SizedBox(width: 8),
                ...MuscleGroup.values.map(
                  (m) => Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: _FilterChip(
                      label: m.label(l10n),
                      selected: _selectedMuscle == m,
                      onTap: () => setState(
                        () => _selectedMuscle = _selectedMuscle == m ? null : m,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: exercisesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text(e.toString())),
              data: (all) {
                final query = _searchController.text.trim().toLowerCase();
                final filtered = all.where((ex) {
                  if (_selectedMuscle != null &&
                      ex.muscleGroup != _selectedMuscle) {
                    return false;
                  }
                  if (query.isEmpty) return true;
                  return ex.nameAr.toLowerCase().contains(query) ||
                      ex.nameEn.toLowerCase().contains(query);
                }).toList();

                if (filtered.isEmpty) {
                  return Center(
                    child: Text(
                      l10n.exercisesEmpty,
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final ex = filtered[index];
                    return Card(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () => _openExerciseSheet(context, existing: ex),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceElevated,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  _equipmentIcon(ex.equipmentType),
                                  color: AppColors.lime,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            ex.localizedName(locale),
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        if (ex.isCustom) ...[
                                          const SizedBox(width: 6),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.limeMuted,
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              l10n.exercisesCustomBadge,
                                              style: const TextStyle(
                                                color: AppColors.lime,
                                                fontSize: 10,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${ex.muscleGroup.label(l10n)} • ${ex.equipmentType.label(l10n)} • ${ex.restSeconds}s',
                                      style: const TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 12,
                                      ),
                                    ),
                                    if (ex.note.isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        ex.note,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: AppColors.gold,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.edit_outlined,
                                color: AppColors.textMuted,
                                size: 20,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  IconData _equipmentIcon(EquipmentType type) {
    switch (type) {
      case EquipmentType.barbell:
        return Icons.fitness_center_rounded;
      case EquipmentType.dumbbell:
        return Icons.sports_handball_rounded;
      case EquipmentType.bodyweight:
        return Icons.accessibility_new_rounded;
      case EquipmentType.time:
        return Icons.timer_outlined;
    }
  }

  Future<void> _openExerciseSheet(
    BuildContext context, {
    Exercise? existing,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _ExerciseFormSheet(existing: existing),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        AppHaptics.tap();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.lime : AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.lime : AppColors.border,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: selected ? AppColors.background : AppColors.textSecondary,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}

class _ExerciseFormSheet extends ConsumerStatefulWidget {
  const _ExerciseFormSheet({this.existing});
  final Exercise? existing;

  @override
  ConsumerState<_ExerciseFormSheet> createState() => _ExerciseFormSheetState();
}

class _ExerciseFormSheetState extends ConsumerState<_ExerciseFormSheet> {
  late final TextEditingController _nameAr;
  late final TextEditingController _nameEn;
  late final TextEditingController _note;
  late final TextEditingController _rest;
  late MuscleGroup _muscle;
  late EquipmentType _equipment;

  @override
  void initState() {
    super.initState();
    final ex = widget.existing;
    _nameAr = TextEditingController(text: ex?.nameAr ?? '');
    _nameEn = TextEditingController(text: ex?.nameEn ?? '');
    _note = TextEditingController(text: ex?.note ?? '');
    _rest = TextEditingController(text: (ex?.restSeconds ?? 90).toString());
    _muscle = ex?.muscleGroup ?? MuscleGroup.chest;
    _equipment = ex?.equipmentType ?? EquipmentType.barbell;
  }

  @override
  void dispose() {
    _nameAr.dispose();
    _nameEn.dispose();
    _note.dispose();
    _rest.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final isEditing = widget.existing != null;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    isEditing ? l10n.exercisesEdit : l10n.exercisesNew,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                if (isEditing && widget.existing!.isCustom)
                  IconButton(
                    icon: const Icon(Icons.delete_outline,
                        color: AppColors.danger),
                    onPressed: _confirmDelete,
                  ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameAr,
              decoration: InputDecoration(labelText: l10n.exercisesNameAr),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _nameEn,
              decoration: InputDecoration(labelText: l10n.exercisesNameEn),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<MuscleGroup>(
                    initialValue: _muscle,
                    dropdownColor: AppColors.surfaceElevated,
                    decoration:
                        InputDecoration(labelText: l10n.exercisesMuscleGroup),
                    items: MuscleGroup.values
                        .map(
                          (m) => DropdownMenuItem(
                            value: m,
                            child: Text(m.label(l10n)),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _muscle = v);
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<EquipmentType>(
                    initialValue: _equipment,
                    dropdownColor: AppColors.surfaceElevated,
                    decoration:
                        InputDecoration(labelText: l10n.exercisesEquipment),
                    items: EquipmentType.values
                        .map(
                          (e) => DropdownMenuItem(
                            value: e,
                            child: Text(
                              e.label(l10n),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _equipment = v);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _rest,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: l10n.exercisesDefaultRest,
                suffixText: 's',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _note,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: l10n.exercisesNote,
                hintText: l10n.exercisesNoteHint,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _save,
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final ar = _nameAr.text.trim();
    final en = _nameEn.text.trim();
    if (ar.isEmpty && en.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.exercisesNameRequired)),
      );
      return;
    }

    final rest = (int.tryParse(_rest.text.trim()) ?? 90).clamp(15, 600);
    final existing = widget.existing;
    final exercise = Exercise(
      id: existing?.id ?? 'ex_custom_${const Uuid().v4()}',
      nameAr: ar,
      nameEn: en,
      muscleGroup: _muscle,
      equipmentType: _equipment,
      note: _note.text.trim(),
      restSeconds: rest,
      isCustom: existing?.isCustom ?? true,
      createdAt: existing?.createdAt ?? DateTime.now(),
    );

    await ref.read(exercisesProvider.notifier).save(exercise);
    AppHaptics.confirmSet();
    if (mounted) Navigator.pop(context);
  }

  Future<void> _confirmDelete() async {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final ex = widget.existing!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.delete),
        content: Text(l10n.exercisesDeleteConfirm(ex.localizedName(locale))),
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
    if (confirmed == true) {
      await ref.read(exercisesProvider.notifier).deleteOrArchive(ex.id);
      if (mounted) Navigator.pop(context);
    }
  }
}
