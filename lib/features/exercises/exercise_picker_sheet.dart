import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/providers/app_providers.dart';
import '../../domain/models/models.dart';

/// Reusable modal picker for selecting an exercise inside templates or logger.
Future<Exercise?> showExercisePickerSheet(BuildContext context) {
  return showModalBottomSheet<Exercise>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => const _ExercisePickerSheet(),
  );
}

class _ExercisePickerSheet extends ConsumerStatefulWidget {
  const _ExercisePickerSheet();

  @override
  ConsumerState<_ExercisePickerSheet> createState() =>
      _ExercisePickerSheetState();
}

class _ExercisePickerSheetState extends ConsumerState<_ExercisePickerSheet> {
  final _search = TextEditingController();
  MuscleGroup? _muscle;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final exercisesAsync = ref.watch(exercisesProvider);

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (_, scrollController) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: l10n.exercisesSearchHint,
                prefixIcon: const Icon(Icons.search_rounded),
              ),
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                ChoiceChip(
                  label: Text(l10n.exercisesAll),
                  selected: _muscle == null,
                  selectedColor: AppColors.lime,
                  labelStyle: TextStyle(
                    color: _muscle == null
                        ? AppColors.background
                        : AppColors.textSecondary,
                    fontWeight: FontWeight.w700,
                  ),
                  onSelected: (_) => setState(() => _muscle = null),
                ),
                const SizedBox(width: 8),
                ...MuscleGroup.values.map(
                  (m) => Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: ChoiceChip(
                      label: Text(m.label(l10n)),
                      selected: _muscle == m,
                      selectedColor: AppColors.lime,
                      labelStyle: TextStyle(
                        color: _muscle == m
                            ? AppColors.background
                            : AppColors.textSecondary,
                        fontWeight: FontWeight.w700,
                      ),
                      onSelected: (_) => setState(
                        () => _muscle = _muscle == m ? null : m,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: exercisesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text(e.toString())),
              data: (all) {
                final q = _search.text.trim().toLowerCase();
                final list = all.where((e) {
                  if (_muscle != null && e.muscleGroup != _muscle) return false;
                  if (q.isEmpty) return true;
                  return e.nameAr.toLowerCase().contains(q) ||
                      e.nameEn.toLowerCase().contains(q);
                }).toList();

                return ListView.builder(
                  controller: scrollController,
                  itemCount: list.length,
                  itemBuilder: (ctx, i) {
                    final ex = list[i];
                    return ListTile(
                      title: Text(
                        ex.localizedName(locale),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        '${ex.muscleGroup.label(l10n)} • ${ex.equipmentType.label(l10n)}',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      trailing: const Icon(
                        Icons.add_circle_outline_rounded,
                        color: AppColors.lime,
                      ),
                      onTap: () => Navigator.pop(ctx, ex),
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
}
