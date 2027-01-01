import 'dart:io';

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/app_controller.dart';
import '../theme/app_theme.dart';

/// Displays the offline-first cloud sync outbox queue, SQLite integrity check,
/// and checksum-verified JSON snapshot export/import.
class SyncIntegrityScreen extends StatefulWidget {
  const SyncIntegrityScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<SyncIntegrityScreen> createState() => _SyncIntegrityScreenState();
}

class _SyncIntegrityScreenState extends State<SyncIntegrityScreen> {
  List<SyncQueueItem> _queue = const [];
  List<File> _jsonExports = const [];
  String _integrityStatus = 'Not checked yet';
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final q = await widget.controller.syncService.getQueue();
    final files = await widget.controller.syncService.listJsonExports();
    if (!mounted) return;
    setState(() {
      _queue = q;
      _jsonExports = files;
    });
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _runIntegrityCheck() async {
    setState(() => _busy = true);
    try {
      final result = await widget.controller.checkDatabaseIntegrity();
      if (!mounted) return;
      setState(() => _integrityStatus = result);
      _snack('SQLite integrity check: $result');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _exportJson() async {
    setState(() => _busy = true);
    try {
      final path = await widget.controller.exportChecksummedJsonBackup();
      await _reload();
      _snack('Checksummed JSON exported:\n$path');
    } catch (e) {
      _snack('Export failed: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _importJson(File file) async {
    setState(() => _busy = true);
    try {
      await widget.controller.importChecksummedJsonBackup(file.path);
      _snack('Checksum verified & snapshot merged.');
    } catch (e) {
      _snack('Import failed: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _simulateSync() async {
    setState(() => _busy = true);
    try {
      final count = await widget.controller.simulateCloudSync();
      await _reload();
      _snack('Marked $count queued item(s) synced (offline outbox demo).');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pending = _queue.where((i) => i.isPending).length;
    return Scaffold(
      appBar: AppBar(title: const Text('Sync Queue & Data Integrity')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(
                Icons.health_and_safety_rounded,
                color: AppTheme.navyBlue,
              ),
              title: const Text('Database Integrity (SQLite PRAGMA)'),
              subtitle: Text('Status: $_integrityStatus'),
              trailing: FilledButton.tonal(
                onPressed: _busy ? null : _runIntegrityCheck,
                child: const Text('Verify'),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Checksummed JSON Snapshots',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Export portable content & progress packs verified with a SHA-style integrity digest before import.',
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton.icon(
                        onPressed: _busy ? null : _exportJson,
                        icon: const Icon(Icons.file_upload_outlined),
                        label: const Text('Export JSON'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  for (final f in _jsonExports)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.description_outlined),
                      title: Text(f.uri.pathSegments.last),
                      trailing: TextButton(
                        onPressed: _busy ? null : () => _importJson(f),
                        child: const Text('Verify & Import'),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Offline Sync Outbox ($pending pending)',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      FilledButton.tonal(
                        onPressed: _busy || pending == 0 ? null : _simulateSync,
                        child: const Text('Mark Synced'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Local mutations are recorded with timestamps so cloud sync can drain this queue later without altering the schema.',
                  ),
                  const SizedBox(height: 8),
                  if (_queue.isEmpty)
                    const Text('Queue is empty.')
                  else
                    for (final item in _queue.take(25))
                      ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          item.isPending
                              ? Icons.cloud_upload_outlined
                              : Icons.cloud_done_rounded,
                        ),
                        title: Text(
                          '${item.operation.toUpperCase()} ${item.entityType} #${item.entityId}',
                        ),
                        subtitle: Text(
                          '${DateFormat('MMM d HH:mm').format(item.createdAt)} • ${item.status}',
                        ),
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
