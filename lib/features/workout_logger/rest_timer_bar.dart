import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/haptics/haptics.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/providers/app_providers.dart';
import '../../domain/models/models.dart';

class RestTimerBar extends ConsumerWidget {
  const RestTimerBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timer = ref.watch(restTimerProvider);
    final l10n = AppLocalizations.of(context);
    if (!timer.isRunning) return const SizedBox.shrink();

    return Material(
      color: AppColors.surfaceElevated,
      elevation: 10,
      child: InkWell(
        onTap: () => _showExpandedTimer(context),
        child: Container(
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: AppColors.lime, width: 1.5)),
          ),
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: timer.progress,
                    minHeight: 4,
                    backgroundColor: AppColors.surfaceHighlight,
                    valueColor: const AlwaysStoppedAnimation(AppColors.lime),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.timer_rounded,
                        color: AppColors.lime, size: 22),
                    const SizedBox(width: 8),
                    Text(
                      formatTimer(timer.remainingSeconds),
                      style: const TextStyle(
                        color: AppColors.lime,
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        timer.exerciseName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    _SmallTimerBtn(
                      label: l10n.restTimerMinus15,
                      onTap: () {
                        AppHaptics.tap();
                        ref.read(restTimerProvider.notifier).adjust(-15);
                      },
                    ),
                    const SizedBox(width: 6),
                    _SmallTimerBtn(
                      label: l10n.restTimerPlus15,
                      onTap: () {
                        AppHaptics.tap();
                        ref.read(restTimerProvider.notifier).adjust(15);
                      },
                    ),
                    const SizedBox(width: 6),
                    TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.textPrimary,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        minimumSize: const Size(0, 38),
                      ),
                      onPressed: () {
                        AppHaptics.tap();
                        ref.read(restTimerProvider.notifier).skip();
                      },
                      child: Text(
                        l10n.restTimerSkip,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showExpandedTimer(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => const _ExpandedRestTimerSheet(),
    );
  }
}

class _SmallTimerBtn extends StatelessWidget {
  const _SmallTimerBtn({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.surfaceHighlight,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _ExpandedRestTimerSheet extends ConsumerWidget {
  const _ExpandedRestTimerSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timer = ref.watch(restTimerProvider);
    final l10n = AppLocalizations.of(context);

    if (!timer.isRunning) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (Navigator.canPop(context)) Navigator.pop(context);
      });
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.restTimerTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 4),
          Text(
            timer.exerciseName,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: 190,
            height: 190,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 190,
                  height: 190,
                  child: CircularProgressIndicator(
                    value: timer.progress,
                    strokeWidth: 10,
                    strokeCap: StrokeCap.round,
                    backgroundColor: AppColors.surfaceHighlight,
                    valueColor: const AlwaysStoppedAnimation(AppColors.lime),
                  ),
                ),
                Text(
                  formatTimer(timer.remainingSeconds),
                  style: const TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.w900,
                    color: AppColors.lime,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 52),
                  ),
                  onPressed: () {
                    AppHaptics.tap();
                    ref.read(restTimerProvider.notifier).adjust(-15);
                  },
                  child: Text(l10n.restTimerMinus15),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 52),
                  ),
                  onPressed: () {
                    AppHaptics.tap();
                    ref.read(restTimerProvider.notifier).adjust(15);
                  },
                  child: Text(l10n.restTimerPlus15),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () {
              AppHaptics.tap();
              ref.read(restTimerProvider.notifier).skip();
            },
            child: Text(l10n.restTimerSkip),
          ),
        ],
      ),
    );
  }
}
