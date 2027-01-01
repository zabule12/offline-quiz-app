import 'dart:convert';
import 'dart:io';

import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';

import '../models/models.dart';
import 'database_service.dart';
import 'security_service.dart';

/// Offline-first sync outbox queue, checksummed JSON backup/restore,
/// and exportable academic performance reports.
class SyncService {
  SyncService(this._database, {SecurityService? securityService})
    : _security = securityService ?? const SecurityService();

  final DatabaseService _database;
  final SecurityService _security;

  Future<void> queueChange({
    required String entityType,
    required String entityId,
    required String operation,
    required Map<String, dynamic> payload,
  }) {
    return _database.enqueueSyncItem(
      SyncQueueItem(
        entityType: entityType,
        entityId: entityId,
        operation: operation,
        payloadJson: jsonEncode(payload),
        createdAt: DateTime.now(),
      ),
    );
  }

  Future<List<SyncQueueItem>> getQueue({bool pendingOnly = false}) {
    return _database.getSyncQueue(pendingOnly: pendingOnly);
  }

  Future<int> getPendingCount() async {
    final pending = await _database.getSyncQueue(pendingOnly: true);
    return pending.length;
  }

  /// Marks pending queue items as synced (demonstrating outbox drainage when
  /// a cloud endpoint is connected in future releases).
  Future<int> simulateCloudSync() async {
    final pending = await _database.getSyncQueue(pendingOnly: true);
    final ids = pending.map((i) => i.id).whereType<int>().toList();
    if (ids.isNotEmpty) {
      await _database.markSyncItemsSynced(ids);
    }
    return ids.length;
  }

  Future<void> clearSynced() => _database.clearSyncedQueueItems();

  Future<Directory> _exportsDir() async {
    final docs = await getApplicationDocumentsDirectory();
    final sep = Platform.pathSeparator;
    final dir = Directory('${docs.path}${sep}exports');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  /// Exports a portable, checksum-verified JSON snapshot of local data.
  Future<String> exportChecksummedJsonBackup() async {
    final snapshot = await _database.exportJsonSnapshot();
    final envelope = _security.wrapWithIntegrity(snapshot);
    final dir = await _exportsDir();
    final stamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final file = File('${dir.path}${Platform.pathSeparator}quiz_snapshot_$stamp.json');
    await file.writeAsString(envelope, flush: true);
    return file.path;
  }

  /// Lists exported checksummed JSON snapshot files.
  Future<List<File>> listJsonExports() async {
    final dir = await _exportsDir();
    final entities = await dir.list().toList();
    final files = entities
        .whereType<File>()
        .where((f) => f.path.endsWith('.json'))
        .toList();
    files.sort((a, b) => b.path.compareTo(a.path));
    return files;
  }

  /// Verifies checksum and imports questions/chapters/subjects from a JSON file.
  Future<void> importChecksummedJsonBackup(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw ArgumentError('Snapshot file not found.');
    }
    final raw = await file.readAsString();
    final payload = _security.unwrapAndVerify(raw);
    await _database.importJsonSnapshot(payload);
  }

  /// Exports an offline CSV academic performance report.
  Future<String> exportProgressReportCsv({
    required User? user,
    required ProgressSummary? summary,
    required List<QuizAttempt> history,
  }) async {
    final buf = StringBuffer();
    buf.writeln('Offline Quiz App - Academic Performance Report');
    buf.writeln('Student,"${(user?.name ?? 'Student').replaceAll('"', '""')}"');
    buf.writeln(
      'Department,"${(user?.department ?? 'Undeclared').replaceAll('"', '""')}"',
    );
    buf.writeln('Generated,"${DateTime.now().toIso8601String()}"');
    if (summary != null) {
      buf.writeln('Total Attempts,${summary.totalAttempts}');
      buf.writeln('Average Score %,${summary.averageScore.toStringAsFixed(1)}');
      buf.writeln('Best Score %,${summary.bestScore.toStringAsFixed(1)}');
      buf.writeln('Current Streak Days,${summary.currentStreakDays}');
    }
    buf.writeln('');
    buf.writeln('Attempt Date,Subject,Chapter,Mode,Correct,Total,Score %');
    for (final a in history) {
      final subj = (a.subjectName ?? '').replaceAll('"', '""');
      final chap = (a.chapterTitle ?? '').replaceAll('"', '""');
      buf.writeln(
        '"${DateFormat('yyyy-MM-dd HH:mm').format(a.completedAt)}","$subj","$chap",${a.mode.label},${a.correctAnswers},${a.totalQuestions},${a.scorePercentage.toStringAsFixed(1)}',
      );
    }

    final dir = await _exportsDir();
    final stamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final file = File('${dir.path}${Platform.pathSeparator}progress_report_$stamp.csv');
    await file.writeAsString(buf.toString(), flush: true);
    return file.path;
  }
}
