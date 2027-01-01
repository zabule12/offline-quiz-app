import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/app_controller.dart';
import '../services/localization_service.dart';
import '../widgets/widgets.dart';
import 'account_screen.dart';
import 'exam_schedule_screen.dart';
import 'profile_setup.dart';
import 'question_manager_screen.dart';
import 'sync_integrity_screen.dart';

/// Displays the single-device student profile, settings, and offline SQLite backup/restore.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  List<BackupFileInfo> _backups = const [];
  bool _busyBackup = false;

  @override
  void initState() {
    super.initState();
    _refreshBackups();
  }

  Future<void> _refreshBackups() async {
    final list = await widget.controller.listBackups();
    if (!mounted) return;
    setState(() => _backups = list);
  }

  Future<void> _openEditProfile() async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => ProfileSetupScreen(
          controller: widget.controller,
          isEditing: true,
        ),
      ),
    );
    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated locally.')),
      );
    }
  }

  Future<void> _resetProfileData() async {
    final confirmed = await ConfirmActionDialog.show(
      context,
      title: 'Reset Profile Data',
      message: 'This will delete all quiz history and progress. Continue?',
      confirmLabel: 'Reset',
      isDestructive: true,
    );
    if (!confirmed) return;

    await widget.controller.resetProfile();
    if (!mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _showAboutDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Image.asset(
            'assets/icon/app_icon.png',
            width: 56,
            height: 56,
            fit: BoxFit.contain,
            semanticLabel: 'Offline Quiz App logo',
          ),
        ),
        title: const Text('Offline Quiz App'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Study anywhere, even offline.',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 8),
            Text('Version: 1.0.0'),
            SizedBox(height: 6),
            Text('Status: Works without internet'),
            SizedBox(height: 10),
            Text(
              'All subjects, quizzes, student profile data, and analytics are stored locally in SQLite on your device.',
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _exportBackup() async {
    setState(() => _busyBackup = true);
    try {
      final path = await widget.controller.exportBackup();
      await _refreshBackups();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Backup exported to:\n$path')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Backup failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _busyBackup = false);
    }
  }

  Future<void> _restoreBackup(BackupFileInfo backup) async {
    final ok = await ConfirmActionDialog.show(
      context,
      title: 'Restore Database Backup',
      message:
          'Replace current local quiz data with "${backup.fileName}"? Existing unsaved progress will be overwritten.',
      confirmLabel: 'Restore',
      isDestructive: true,
    );
    if (!ok) return;

    setState(() => _busyBackup = true);
    try {
      await widget.controller.restoreBackup(backup.path);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Database restored successfully.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Restore failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _busyBackup = false);
    }
  }

  Future<void> _resetSeedData() async {
    final ok = await ConfirmActionDialog.show(
      context,
      title: 'Reset to Seed Database',
      message:
          'Restore the original university subjects, chapters, and sample questions? Quiz history will be cleared.',
      confirmLabel: 'Reset',
      isDestructive: true,
    );
    if (!ok) return;
    await widget.controller.resetSeedData();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Database reset to initial seed state.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final ctrl = widget.controller;
    final user = ctrl.activeUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Profile & Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            elevation: 0,
            color: colorScheme.surfaceContainerLow,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: colorScheme.outlineVariant),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: colorScheme.primaryContainer,
                    foregroundColor: colorScheme.onPrimaryContainer,
                    child: Text(
                      user != null && user.name.isNotEmpty
                          ? user.name[0].toUpperCase()
                          : 'S',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.name ?? User.defaultName,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Department: ${user?.department ?? User.defaultDepartment}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Student ID: ${user?.displayStudentId ?? 'Not provided'}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        if (user != null)
                          Text(
                            'Created: ${DateFormat('MMM d, y').format(user.createdAt)}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Edit Profile',
                    onPressed: _openEditProfile,
                    icon: const Icon(Icons.edit_outlined),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Profile Options',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: colorScheme.outlineVariant),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.manage_accounts_outlined),
                  title: const Text('Change Name/Department/Student ID'),
                  subtitle: const Text(
                    'Update your local student details',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: _openEditProfile,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(
                    Icons.delete_forever_outlined,
                    color: colorScheme.error,
                  ),
                  title: Text(
                    'Reset Profile Data',
                    style: TextStyle(color: colorScheme.error),
                  ),
                  subtitle: const Text(
                    'Clear profile, quiz history, and start fresh',
                  ),
                  onTap: _resetProfileData,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.info_outline_rounded),
                  title: const Text('About'),
                  subtitle: const Text('Version 1.0.0 • Works without internet'),
                  onTap: _showAboutDialog,
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Text(
            'Academic Tools & Future-Ready Modules',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: colorScheme.outlineVariant),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.verified_user_outlined),
                  title: Text(ctrl.tr('accounts')),
                  subtitle: Text(
                    ctrl.activeAccount != null
                        ? '${ctrl.activeAccount!.displayName} (${ctrl.activeAccount!.role.label})'
                        : 'Multi-user accounts, roles & local App Lock PIN',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => AccountScreen(controller: ctrl),
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.alarm_rounded),
                  title: Text(ctrl.tr('exam_schedule')),
                  subtitle: Text(
                    '${ctrl.scheduledExams.length} scheduled exam(s) • countdown & auto-submit',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ExamScheduleScreen(controller: ctrl),
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.edit_note_rounded),
                  title: Text(ctrl.tr('question_manager')),
                  subtitle: const Text(
                    'Add, edit, delete courses, chapters & questions',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => QuestionManagerScreen(controller: ctrl),
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.sync_rounded),
                  title: Text(ctrl.tr('sync_queue')),
                  subtitle: Text(
                    '${ctrl.pendingSyncCount} pending change(s) • checksummed JSON & PRAGMA check',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => SyncIntegrityScreen(controller: ctrl),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Text(
            ctrl.tr('accessibility'),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<AppLanguage>(
            initialValue: ctrl.language,
            decoration: const InputDecoration(
              labelText: 'Language & Layout Direction',
              border: OutlineInputBorder(),
            ),
            items: [
              for (final lang in AppLanguage.values)
                DropdownMenuItem(value: lang, child: Text(lang.label)),
            ],
            onChanged: (lang) {
              if (lang != null) ctrl.setLanguage(lang);
            },
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Text Size: ${(ctrl.textScaleFactor * 100).round()}%',
                  style: theme.textTheme.bodyMedium,
                ),
              ),
              Expanded(
                flex: 2,
                child: Slider(
                  value: ctrl.textScaleFactor,
                  min: 0.85,
                  max: 1.4,
                  divisions: 11,
                  label: '${(ctrl.textScaleFactor * 100).round()}%',
                  onChanged: (v) => ctrl.setTextScaleFactor(v),
                ),
              ),
            ],
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('High-Contrast Borders'),
            subtitle: const Text(
              'Strengthens outlines for improved readability',
            ),
            value: ctrl.highContrast,
            onChanged: (v) => ctrl.setHighContrast(v),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<TimerMode>(
            initialValue: ctrl.defaultTimerMode,
            decoration: const InputDecoration(
              labelText: 'Default Quiz Timer Mode',
              border: OutlineInputBorder(),
            ),
            items: [
              for (final tm in TimerMode.values)
                DropdownMenuItem(value: tm, child: Text(tm.label)),
            ],
            onChanged: (tm) {
              if (tm != null) ctrl.setDefaultPreferences(timerMode: tm);
            },
          ),
          const SizedBox(height: 22),
          Text(
            'Preferences',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<ThemeMode>(
            initialValue: ctrl.themeMode,
            decoration: const InputDecoration(
              labelText: 'App Theme',
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(
                value: ThemeMode.system,
                child: Text('System Default'),
              ),
              DropdownMenuItem(value: ThemeMode.light, child: Text('Light')),
              DropdownMenuItem(value: ThemeMode.dark, child: Text('Dark')),
            ],
            onChanged: (m) {
              if (m != null) ctrl.setThemeMode(m);
            },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<QuizMode>(
            initialValue: ctrl.defaultMode,
            decoration: const InputDecoration(
              labelText: 'Default Quiz Mode',
              border: OutlineInputBorder(),
            ),
            items: [
              for (final m in QuizMode.values)
                DropdownMenuItem(value: m, child: Text(m.label)),
            ],
            onChanged: (m) {
              if (m != null) ctrl.setDefaultPreferences(mode: m);
            },
          ),
          const SizedBox(height: 22),
          Text(
            'Offline Backup & Restore (SQLite)',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Export your local SQLite database file to device storage or restore a previous offline backup.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: _busyBackup ? null : _exportBackup,
                icon: const Icon(Icons.backup_outlined),
                label: const Text('Export Backup'),
              ),
              OutlinedButton.icon(
                onPressed: _busyBackup ? null : _resetSeedData,
                icon: const Icon(Icons.restart_alt_rounded),
                label: const Text('Reset Seed Data'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_backups.isEmpty)
            Text(
              'No local backup files created yet.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            )
          else
            for (final b in _backups)
              Card(
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: colorScheme.outlineVariant),
                ),
                child: ListTile(
                  leading: const Icon(Icons.storage_rounded),
                  title: Text(b.fileName),
                  subtitle: Text(
                    '${DateFormat('MMM d, y • HH:mm').format(b.createdAt)} • ${(b.sizeBytes / 1024).toStringAsFixed(1)} KB',
                  ),
                  trailing: TextButton(
                    onPressed: _busyBackup ? null : () => _restoreBackup(b),
                    child: const Text('Restore'),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
