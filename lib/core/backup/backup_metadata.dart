final class BackupMetadata {
  const BackupMetadata({
    required this.id,
    required this.schemaVersion,
    required this.createdAt,
    required this.appVersion,
    required this.checksum,
  });

  final String id;
  final int schemaVersion;
  final DateTime createdAt;
  final String appVersion;
  final String checksum;

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'id': id,
      'schemaVersion': schemaVersion,
      'createdAt': createdAt.toIso8601String(),
      'appVersion': appVersion,
      'checksum': checksum,
    };
  }

  factory BackupMetadata.fromJson(Map<String, Object?> json) {
    return BackupMetadata(
      id: json['id']! as String,
      schemaVersion: json['schemaVersion']! as int,
      createdAt: DateTime.parse(json['createdAt']! as String),
      appVersion: json['appVersion']! as String,
      checksum: json['checksum']! as String,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is BackupMetadata &&
        other.id == id &&
        other.schemaVersion == schemaVersion &&
        other.createdAt == createdAt &&
        other.appVersion == appVersion &&
        other.checksum == checksum;
  }

  @override
  int get hashCode =>
      Object.hash(id, schemaVersion, createdAt, appVersion, checksum);
}
