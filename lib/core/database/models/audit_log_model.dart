import 'model_helpers.dart';

final class AuditLogModel {
  const AuditLogModel({
    this.id,
    required this.eventType,
    required this.entityType,
    this.entityId,
    required this.message,
    this.metadataJson,
    required this.createdAt,
  });

  factory AuditLogModel.create({
    required String eventType,
    required String entityType,
    int? entityId,
    required String message,
    String? metadataJson,
  }) {
    return AuditLogModel(
      eventType: eventType,
      entityType: entityType,
      entityId: entityId,
      message: message,
      metadataJson: metadataJson,
      createdAt: utcNowIso(),
    );
  }

  final int? id;
  final String eventType;
  final String entityType;
  final int? entityId;
  final String message;
  final String? metadataJson;
  final String createdAt;

  factory AuditLogModel.fromMap(Map<String, Object?> map) => AuditLogModel(
    id: map['id'] as int?,
    eventType: map['event_type']! as String,
    entityType: map['entity_type']! as String,
    entityId: map['entity_id'] as int?,
    message: map['message']! as String,
    metadataJson: map['metadata_json'] as String?,
    createdAt: map['created_at']! as String,
  );

  Map<String, Object?> toMap() => <String, Object?>{
    'id': id,
    'event_type': eventType,
    'entity_type': entityType,
    'entity_id': entityId,
    'message': message,
    'metadata_json': metadataJson,
    'created_at': createdAt,
  };

  AuditLogModel copyWith({int? id, String? message, String? metadataJson}) {
    return AuditLogModel(
      id: id ?? this.id,
      eventType: eventType,
      entityType: entityType,
      entityId: entityId,
      message: message ?? this.message,
      metadataJson: metadataJson ?? this.metadataJson,
      createdAt: createdAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AuditLogModel && mapEquals(other.toMap(), toMap());

  @override
  int get hashCode => mapHash(toMap());
}
