import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/constants/app_colors.dart';
import '../../core/haptics/haptics.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/notifications/notification_service.dart';
import '../../core/providers/app_providers.dart';
import '../../domain/services/backup_service.dart';
import '../exercises/exercises_screen.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  int _defaultRest = 90;
  bool _weeklyReminder = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final repo = await ref.read(repositoryProvider.future);
    final rest = await repo.getDefaultRestSeconds();
    final rem = await repo.getWeeklyBackupReminder();
    if (mounted) {
      setState(() {
        _defaultRest = rest;
        _weeklyReminder = rem;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = ref.watch(localeProvider);
    final lastBackup = ref.watch(lastBackupDateProvider).value;
    final dateFmt = DateFormat('d MMM yyyy • HH:mm', locale.languageCode);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          // Language Switcher (Arabic RTL <-> English LTR)
          _SectionLabel(l10n.settingsLanguage),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  Expanded(
                    child: _LangButton(
                      label: l10n.settingsArabic,
                      selected: locale.languageCode == 'ar',
                      onTap: () {
                        AppHaptics.tap();
                        ref.read(localeProvider.notifier).setLocale('ar');
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _LangButton(
                      label: l10n.settingsEnglish,
                      selected: locale.languageCode == 'en',
                      onTap: () {
                        AppHaptics.tap();
                        ref.read(localeProvider.notifier).setLocale('en');
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 18),
          _SectionLabel(l10n.settingsLibrarySection),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.list_alt_rounded,
                      color: AppColors.lime),
                  title: Text(
                    l10n.settingsManageExercises,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(l10n.settingsManageExercisesSub),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ExercisesScreen(),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading:
                      const Icon(Icons.timer_rounded, color: AppColors.lime),
                  title: Text(
                    l10n.settingsRestDefault,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  trailing: DropdownButton<int>(
                    value: _defaultRest,
                    underline: const SizedBox.shrink(),
                    dropdownColor: AppColors.surfaceElevated,
                    items: const [45, 60, 75, 90, 120, 150, 180]
                        .map(
                          (s) => DropdownMenuItem(
                            value: s,
                            child: Text(l10n.settingsSecondsShort(s)),
                          ),
                        )
                        .toList(),
                    onChanged: (v) async {
                      if (v == null) return;
                      setState(() => _defaultRest = v);
                      final repo = await ref.read(repositoryProvider.future);
                      await repo.setDefaultRestSeconds(v);
                    },
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),
          _SectionLabel(l10n.settingsBackupSection),
          Card(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Row(
                    children: [
                      const Icon(Icons.history_rounded,
                          size: 16, color: AppColors.textSecondary),
                      const SizedBox(width: 6),
                      Text(
                        lastBackup != null
                            ? l10n.settingsLastBackup(dateFmt.format(lastBackup))
                            : l10n.settingsNeverBackedUp,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.upload_file_rounded,
                      color: AppColors.lime),
                  title: Text(
                    l10n.settingsExportBackup,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(l10n.settingsExportSubtitle),
                  trailing: _busy
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.chevron_right_rounded),
                  onTap: _busy ? null : _exportBackup,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.download_rounded,
                      color: AppColors.gold),
                  title: Text(
                    l10n.settingsImportBackup,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(l10n.settingsImportSubtitle),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: _busy ? null : _importBackup,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  activeThumbColor: AppColors.lime,
                  secondary: const Icon(Icons.notifications_active_outlined,
                      color: AppColors.lime),
                  title: Text(
                    l10n.settingsWeeklyReminder,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(l10n.settingsWeeklyReminderSub),
                  value: _weeklyReminder,
                  onChanged: (enabled) async {
                    setState(() => _weeklyReminder = enabled);
                    final repo = await ref.read(repositoryProvider.future);
                    await repo.setWeeklyBackupReminder(enabled);
                    await NotificationService.instance
                        .scheduleWeeklyBackupReminder(
                      enabled: enabled,
                      title: l10n.backupReminderNotifTitle,
                      body: l10n.backupReminderNotifBody,
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
          Center(
            child: Text(
              l10n.settingsOfflineBadge,
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _exportBackup() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      final repo = await ref.read(repositoryProvider.future);
      final json = await repo.exportBackupJson();
      final dir = await getTemporaryDirectory();
      final dateStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
      final file = File(p.join(dir.path, 'hadeed_backup_$dateStr.json'));
      await file.writeAsString(json);

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          subject: 'Hadeed Backup $dateStr',
        ),
      );

      await repo.setLastBackupDate(DateTime.now());
      ref.invalidate(lastBackupDateProvider);
      if (_weeklyReminder) {
        await NotificationService.instance.scheduleWeeklyBackupReminder(
          enabled: true,
          title: l10n.backupReminderNotifTitle,
          body: l10n.backupReminderNotifBody,
        );
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.backupExportSuccess)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _importBackup() async {
    final l10n = AppLocalizations.of(context);
    final locale = ref.read(localeProvider);
    try {
      final picked = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );
      if (picked.isEmpty) return;

      final file = picked.first;
      final path = file.path;
      if (path == null) return;
      final rawJson = await File(path).readAsString();

      final ParsedBackup parsed;
      try {
        parsed = BackupService.parseAndValidate(rawJson);
      } on BackupFormatException catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.backupInvalidFile(e.message))),
          );
        }
        return;
      }

      final repo = await ref.read(repositoryProvider.future);
      final currentStats = await repo.getBackupStats();
      if (!mounted) return;

      final dateFmt = DateFormat('d MMM yyyy • HH:mm', locale.languageCode);
      final mode = await showDialog<BackupImportMode>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.backupImportTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.backupImportDate(dateFmt.format(parsed.exportedAt)),
                style: const TextStyle(
                  color: AppColors.lime,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.backupImportWarning,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 14),
              _CompareRow(
                label: '',
                left: l10n.backupStatsLabel,
                right: l10n.backupCurrentLabel,
                header: true,
              ),
              _CompareRow(
                label: l10n.backupWorkouts,
                left: '${parsed.stats.workouts}',
                right: '${currentStats.workouts}',
              ),
              _CompareRow(
                label: l10n.backupSets,
                left: '${parsed.stats.sets}',
                right: '${currentStats.sets}',
              ),
              _CompareRow(
                label: l10n.backupTemplates,
                left: '${parsed.stats.templates}',
                right: '${currentStats.templates}',
              ),
              _CompareRow(
                label: l10n.backupExercises,
                left: '${parsed.stats.exercises}',
                right: '${currentStats.exercises}',
              ),
              _CompareRow(
                label: l10n.backupBodyWeights,
                left: '${parsed.stats.bodyWeights}',
                right: '${currentStats.bodyWeights}',
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, BackupImportMode.merge),
              child: Text(
                l10n.backupMerge,
                style: const TextStyle(
                  color: AppColors.lime,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, BackupImportMode.replace),
              child: Text(
                l10n.backupReplace,
                style: const TextStyle(color: AppColors.danger),
              ),
            ),
          ],
        ),
      );

      if (mode == null) return;

      if (mode == BackupImportMode.replace && mounted) {
        final reallyReplace = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(l10n.backupReplaceConfirmTitle),
            content: Text(l10n.backupReplaceConfirmBody),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(l10n.cancel),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(
                  l10n.confirm,
                  style: const TextStyle(
                    color: AppColors.danger,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        );
        if (reallyReplace != true) return;
      }

      setState(() => _busy = true);
      await repo.importBackup(parsed, mode);
      invalidateAllDataProviders(ref);
      AppHaptics.confirmSet();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.backupImportSuccess)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 4, bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _LangButton extends StatelessWidget {
  const _LangButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: selected ? AppColors.lime : AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.lime : AppColors.border,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: selected ? AppColors.background : AppColors.textPrimary,
            fontWeight: FontWeight.w800,
            fontSize: 15,
          ),
        ),
      ),
    );
  }
}

class _CompareRow extends StatelessWidget {
  const _CompareRow({
    required this.label,
    required this.left,
    required this.right,
    this.header = false,
  });

  final String label;
  final String left;
  final String right;
  final bool header;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: header ? 11 : 13,
      fontWeight: header ? FontWeight.w700 : FontWeight.w600,
      color: header ? AppColors.textSecondary : AppColors.textPrimary,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(flex: 3, child: Text(label, style: style)),
          Expanded(
            flex: 2,
            child: Text(left, textAlign: TextAlign.center, style: style),
          ),
          Expanded(
            flex: 2,
            child: Text(right, textAlign: TextAlign.center, style: style),
          ),
        ],
      ),
    );
  }
}
