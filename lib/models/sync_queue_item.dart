/// Represents a pending offline mutation queued for future cloud synchronization.
class SyncQueueItem {
  const SyncQueueItem({
    this.id,
    required this.entityType,
    required this.entityId,
    required this.operation,
    required this.payloadJson,
    this.status = 'pending',
    required this.createdAt,
  });

  final int? id;
  final String entityType; // profile | attempt | question | chapter | subject | exam
  final String entityId;
  final String operation; // create | update | delete
  final String payloadJson;
  final String status; // pending | synced
  final DateTime createdAt;

  bool get isPending => status == 'pending';

  factory SyncQueueItem.fromMap(Map<String, dynamic> map) {
    return SyncQueueItem(
      id: (map['id'] as num?)?.toInt(),
      entityType: (map['entity_type'] as String?) ?? '',
      entityId: (map['entity_id'] as String?) ?? '',
      operation: (map['operation'] as String?) ?? 'update',
      payloadJson: (map['payload_json'] as String?) ?? '{}',
      status: (map['status'] as String?) ?? 'pending',
      createdAt:
          DateTime.tryParse(map['created_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'entity_type': entityType,
      'entity_id': entityId,
      'operation': operation,
      'payload_json': payloadJson,
      'status': status,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
