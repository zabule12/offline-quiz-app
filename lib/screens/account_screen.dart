import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/app_controller.dart';
import '../theme/app_theme.dart';

/// Offline multi-user account management, student/instructor role switching,
/// recovery-code password reset, and optional local App Lock PIN screen.
class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  List<AuthAccount> _accounts = const [];
  bool _hasPinLock = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final accounts = await widget.controller.authService.listAccounts();
    final hasPin = await widget.controller.authService.hasAppLockPin();
    if (!mounted) return;
    setState(() {
      _accounts = accounts;
      _hasPinLock = hasPin;
      _loading = false;
    });
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _openRegisterDialog() async {
    final userCtrl = TextEditingController();
    final nameCtrl = TextEditingController();
    final idCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    String dept = User.availableDepartments.first;
    AccountRole role = AccountRole.student;

    final created = await showDialog<({AuthAccount account, String recoveryCode})>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Create Local Account'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: userCtrl,
                  decoration: const InputDecoration(labelText: 'Username'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Full Name'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: dept,
                  decoration: const InputDecoration(labelText: 'Department'),
                  items: [
                    for (final d in User.availableDepartments)
                      DropdownMenuItem(value: d, child: Text(d)),
                  ],
                  onChanged: (v) {
                    if (v != null) setLocal(() => dept = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: idCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Student ID (optional)',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: passCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Password (4+ chars)',
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<AccountRole>(
                  initialValue: role,
                  decoration: const InputDecoration(labelText: 'Role'),
                  items: [
                    for (final r in AccountRole.values)
                      DropdownMenuItem(value: r, child: Text(r.label)),
                  ],
                  onChanged: (v) {
                    if (v != null) setLocal(() => role = v);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                try {
                  final res = await widget.controller.authService.register(
                    username: userCtrl.text,
                    displayName: nameCtrl.text,
                    department: dept,
                    studentId: idCtrl.text,
                    password: passCtrl.text,
                    role: role,
                  );
                  if (ctx.mounted) Navigator.of(ctx).pop(res);
                } catch (e) {
                  _snack(e.toString());
                }
              },
              child: const Text('Register'),
            ),
          ],
        ),
      ),
    );

    if (created != null) {
      await widget.controller.syncAccountChanged();
      await _reload();
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          icon: const Icon(Icons.key_rounded, color: AppTheme.goldenYellow),
          title: const Text('Save Your Recovery Code'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Keep this offline code safely. It lets you reset your password without internet:',
              ),
              const SizedBox(height: 12),
              SelectableText(
                created.recoveryCode,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Saved'),
            ),
          ],
        ),
      );
    }
  }

  Future<void> _openSignInDialog([String prefillUsername = '']) async {
    final userCtrl = TextEditingController(text: prefillUsername);
    final passCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign In (Offline)'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: userCtrl,
              decoration: const InputDecoration(labelText: 'Username'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: passCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Password'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              try {
                await widget.controller.authService.signIn(
                  username: userCtrl.text,
                  password: passCtrl.text,
                );
                if (ctx.mounted) Navigator.of(ctx).pop(true);
              } catch (e) {
                _snack(e.toString());
              }
            },
            child: const Text('Sign In'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await widget.controller.syncAccountChanged();
      await _reload();
      _snack('Signed in offline.');
    }
  }

  Future<void> _openRecoveryDialog() async {
    final userCtrl = TextEditingController();
    final codeCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset Password'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: userCtrl,
              decoration: const InputDecoration(labelText: 'Username'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: codeCtrl,
              decoration: const InputDecoration(
                labelText: 'Recovery Code (XXXX-XXXX)',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: passCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'New Password'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              try {
                await widget.controller.authService
                    .resetPasswordWithRecoveryCode(
                  username: userCtrl.text,
                  recoveryCode: codeCtrl.text,
                  newPassword: passCtrl.text,
                );
                if (ctx.mounted) Navigator.of(ctx).pop(true);
              } catch (e) {
                _snack(e.toString());
              }
            },
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (ok == true) {
      _snack('Password updated successfully.');
    }
  }

  Future<void> _configureAppLockPin() async {
    final pinCtrl = TextEditingController();
    final saved = await showDialog<String?>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(_hasPinLock ? 'Update or Disable App Lock PIN' : 'Set Local App Lock PIN'),
        content: TextField(
          controller: pinCtrl,
          obscureText: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Enter 4+ digit PIN (blank to disable)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(null),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(pinCtrl.text.trim()),
            child: const Text('Save PIN'),
          ),
        ],
      ),
    );
    if (saved == null) return;
    await widget.controller.authService.setAppLockPin(
      saved.isEmpty ? null : saved,
    );
    await _reload();
    _snack(saved.isEmpty ? 'App lock PIN disabled.' : 'App lock PIN enabled.');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final active = widget.controller.activeAccount;

    return Scaffold(
      appBar: AppBar(title: const Text('Accounts & Local Security')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: AppTheme.goldenYellow,
                      foregroundColor: AppTheme.navyBlue,
                      child: Icon(Icons.verified_user_rounded),
                    ),
                    title: Text(
                      active != null
                          ? '${active.displayName} (@${active.username})'
                          : 'No account signed in',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      active != null
                          ? 'Role: ${active.role.label} • ${active.department}'
                          : 'Using default single-device student profile.',
                    ),
                    trailing: active != null
                        ? TextButton(
                            onPressed: () async {
                              await widget.controller.authService.signOut();
                              await widget.controller.syncAccountChanged();
                              await _reload();
                            },
                            child: const Text('Sign Out'),
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: _openRegisterDialog,
                      icon: const Icon(Icons.person_add_rounded),
                      label: const Text('Register Account'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _openSignInDialog(),
                      icon: const Icon(Icons.login_rounded),
                      label: const Text('Sign In'),
                    ),
                    OutlinedButton.icon(
                      onPressed: _openRecoveryDialog,
                      icon: const Icon(Icons.lock_reset_rounded),
                      label: const Text('Reset Password'),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  'Security Protection',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.pin_rounded),
                    title: const Text('Local App Lock PIN'),
                    subtitle: Text(
                      _hasPinLock
                          ? 'Enabled — salted digest stored locally'
                          : 'Disabled — tap to require a PIN on launch',
                    ),
                    trailing: FilledButton.tonal(
                      onPressed: _configureAppLockPin,
                      child: Text(_hasPinLock ? 'Manage' : 'Enable'),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Saved Local Accounts (${_accounts.length})',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                if (_accounts.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'No registered accounts yet. Register a Student or Instructor account to enable multi-user switching.',
                      ),
                    ),
                  )
                else
                  for (final acc in _accounts)
                    Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: Icon(
                          acc.isInstructor
                              ? Icons.admin_panel_settings_rounded
                              : Icons.school_rounded,
                        ),
                        title: Text('${acc.displayName} (@${acc.username})'),
                        subtitle: Text(
                          '${acc.role.label} • ${acc.department}',
                        ),
                        trailing: Wrap(
                          spacing: 4,
                          children: [
                            TextButton(
                              onPressed: () => _openSignInDialog(acc.username),
                              child: const Text('Switch'),
                            ),
                            IconButton(
                              tooltip: 'Delete account',
                              icon: const Icon(Icons.delete_outline_rounded),
                              onPressed: () async {
                                if (acc.id != null) {
                                  await widget.controller.authService
                                      .deleteAccount(acc.id!);
                                  await widget.controller.syncAccountChanged();
                                  await _reload();
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
              ],
            ),
    );
  }
}
