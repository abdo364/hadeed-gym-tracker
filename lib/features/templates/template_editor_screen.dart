import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_colors.dart';
import '../../core/haptics/haptics.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/providers/app_providers.dart';
import '../../domain/models/models.dart';
import '../exercises/exercise_picker_sheet.dart';

class TemplateEditorScreen extends ConsumerStatefulWidget {
  const TemplateEditorScreen({super.key, this.existing});
  final WorkoutTemplate? existing;

  @override
  ConsumerState<TemplateEditorScreen> createState() =>
      _TemplateEditorScreenState();
}

class _TemplateEditorScreenState extends ConsumerState<TemplateEditorScreen> {
  late final TextEditingController _nameController;
  late List<TemplateExercise> _items;
  late String _templateId;

  @override
  void initState() {
    super.initState();
    _templateId = widget.existing?.id ?? 'tpl_${const Uuid().v4()}';
    _nameController = TextEditingController(text: widget.existing?.name ?? '');
    _items = List<TemplateExercise>.from(widget.existing?.exercises ?? []);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final exercisesAsync = ref.watch(exercisesProvider);
    final exMap = {
      for (final e in exercisesAsync.value ?? const <Exercise>[]) e.id: e,
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.existing == null ? l10n.routinesNew : l10n.routinesEdit,
        ),
        actions: [
          TextButton(
            onPressed: _save,
            child: Text(
              l10n.save,
              style: const TextStyle(
                color: AppColors.lime,
                fontWeight: FontWeight.w800,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: TextField(
              controller: _nameController,
              decoration: InputDecoration(
                hintText: l10n.routinesNameHint,
              ),
            ),
          ),
          Expanded(
            child: ReorderableListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
              itemCount: _items.length,
              onReorder: (oldIndex, newIndex) {
                setState(() {
                  if (newIndex > oldIndex) newIndex -= 1;
                  final moved = _items.removeAt(oldIndex);
                  _items.insert(newIndex, moved);
                });
              },
              itemBuilder: (context, index) {
                final item = _items[index];
                final ex = exMap[item.exerciseId];
                final name = ex?.localizedName(locale) ?? item.exerciseId;

                return Card(
                  key: ValueKey(item.id),
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.drag_handle_rounded,
                              color: AppColors.textMuted,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                name,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                color: AppColors.danger,
                              ),
                              onPressed: () {
                                setState(() => _items.removeAt(index));
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: _MiniCounter(
                                label: l10n.routinesTargetSets,
                                value: item.targetSets,
                                step: 1,
                                min: 1,
                                max: 15,
                                onChanged: (v) {
                                  setState(() {
                                    _items[index] =
                                        item.copyWith(targetSets: v);
                                  });
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _MiniCounter(
                                label: l10n.routinesTargetReps,
                                value: item.targetReps,
                                step: 1,
                                min: 1,
                                max: 120,
                                onChanged: (v) {
                                  setState(() {
                                    _items[index] =
                                        item.copyWith(targetReps: v);
                                  });
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _MiniCounter(
                                label: l10n.routinesRestSeconds,
                                value: item.restSecondsOverride ??
                                    ex?.restSeconds ??
                                    90,
                                step: 15,
                                min: 15,
                                max: 300,
                                onChanged: (v) {
                                  setState(() {
                                    _items[index] = item.copyWith(
                                      restSecondsOverride: v,
                                    );
                                  });
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 52),
                  side: const BorderSide(color: AppColors.lime),
                  foregroundColor: AppColors.lime,
                ),
                onPressed: _addExercise,
                icon: const Icon(Icons.add_rounded),
                label: Text(l10n.routinesAddExercise),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _addExercise() async {
    final picked = await showExercisePickerSheet(context);
    if (picked == null) return;
    AppHaptics.tap();
    setState(() {
      _items.add(
        TemplateExercise(
          id: 'te_${const Uuid().v4()}',
          templateId: _templateId,
          exerciseId: picked.id,
          sortOrder: _items.length,
          targetSets: 3,
          targetReps: picked.equipmentType == EquipmentType.time ? 45 : 10,
        ),
      );
    });
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.routinesNameRequired)),
      );
      return;
    }

    final now = DateTime.now();
    final template = WorkoutTemplate(
      id: _templateId,
      name: name,
      sortOrder: widget.existing?.sortOrder ?? 99,
      createdAt: widget.existing?.createdAt ?? now,
      updatedAt: now,
      exercises: _items,
    );
    await ref.read(templatesProvider.notifier).save(template);
    AppHaptics.confirmSet();
    if (mounted) Navigator.pop(context);
  }
}

class _MiniCounter extends StatelessWidget {
  const _MiniCounter({
    required this.label,
    required this.value,
    required this.step,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int step;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              InkWell(
                onTap: () {
                  final next = (value - step).clamp(min, max);
                  onChanged(next);
                },
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(Icons.remove, size: 18, color: AppColors.textSecondary),
                ),
              ),
              Text(
                '$value',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              InkWell(
                onTap: () {
                  final next = (value + step).clamp(min, max);
                  onChanged(next);
                },
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(Icons.add, size: 18, color: AppColors.lime),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
