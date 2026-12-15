import 'model_helpers.dart';

final class SmokingLogModel {
  const SmokingLogModel({
    this.id,
    required this.logDate,
    required this.cigaretteCount,
    this.cravingLevel,
    this.triggerNotes,
    required this.createdAt,
    required this.updatedAt,
  });

  factory SmokingLogModel.create({
    required String logDate,
    required int cigaretteCount,
    int? cravingLevel,
    String? triggerNotes,
  }) {
    final now = utcNowIso();
    return SmokingLogModel(
      logDate: logDate,
      cigaretteCount: cigaretteCount,
      cravingLevel: cravingLevel,
      triggerNotes: triggerNotes,
      createdAt: now,
      updatedAt: now,
    );
  }

  final int? id;
  final String logDate;
  final int cigaretteCount;
  final int? cravingLevel;
  final String? triggerNotes;
  final String createdAt;
  final String updatedAt;

  factory SmokingLogModel.fromMap(Map<String, Object?> map) => SmokingLogModel(
    id: map['id'] as int?,
    logDate: map['log_date']! as String,
    cigaretteCount: map['cigarette_count']! as int,
    cravingLevel: map['craving_level'] as int?,
    triggerNotes: map['trigger_notes'] as String?,
    createdAt: map['created_at']! as String,
    updatedAt: map['updated_at']! as String,
  );

  Map<String, Object?> toMap() => <String, Object?>{
    'id': id,
    'log_date': logDate,
    'cigarette_count': cigaretteCount,
    'craving_level': cravingLevel,
    'trigger_notes': triggerNotes,
    'created_at': createdAt,
    'updated_at': updatedAt,
  };

  SmokingLogModel copyWith({
    int? id,
    int? cigaretteCount,
    int? cravingLevel,
    String? triggerNotes,
    String? updatedAt,
  }) {
    return SmokingLogModel(
      id: id ?? this.id,
      logDate: logDate,
      cigaretteCount: cigaretteCount ?? this.cigaretteCount,
      cravingLevel: cravingLevel ?? this.cravingLevel,
      triggerNotes: triggerNotes ?? this.triggerNotes,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SmokingLogModel && mapEquals(other.toMap(), toMap());

  @override
  int get hashCode => mapHash(toMap());
}
