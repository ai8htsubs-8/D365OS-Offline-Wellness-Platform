import 'model_helpers.dart';

final class SecurityProfileModel {
  const SecurityProfileModel({
    this.id,
    this.pinHash,
    this.pinSalt,
    this.pinSetAt,
    required this.biometricsEnabled,
    required this.autoLockSeconds,
    required this.failedAttempts,
    this.lockedUntil,
    required this.createdAt,
    required this.updatedAt,
  });

  factory SecurityProfileModel.create({
    String? pinHash,
    String? pinSalt,
    String? pinSetAt,
    bool biometricsEnabled = false,
    int autoLockSeconds = 300,
  }) {
    final now = utcNowIso();
    return SecurityProfileModel(
      pinHash: pinHash,
      pinSalt: pinSalt,
      pinSetAt: pinSetAt,
      biometricsEnabled: biometricsEnabled,
      autoLockSeconds: autoLockSeconds,
      failedAttempts: 0,
      createdAt: now,
      updatedAt: now,
    );
  }

  final int? id;
  final String? pinHash;
  final String? pinSalt;
  final String? pinSetAt;
  final bool biometricsEnabled;
  final int autoLockSeconds;
  final int failedAttempts;
  final String? lockedUntil;
  final String createdAt;
  final String updatedAt;

  bool get hasPin =>
      (pinHash?.isNotEmpty ?? false) && (pinSalt?.isNotEmpty ?? false);

  factory SecurityProfileModel.fromMap(Map<String, Object?> map) {
    return SecurityProfileModel(
      id: map['id'] as int?,
      pinHash: map['pin_hash'] as String?,
      pinSalt: map['pin_salt'] as String?,
      pinSetAt: map['pin_set_at'] as String?,
      biometricsEnabled: (map['biometrics_enabled'] as int? ?? 0) == 1,
      autoLockSeconds: map['auto_lock_seconds'] as int? ?? 300,
      failedAttempts: map['failed_attempts'] as int? ?? 0,
      lockedUntil: map['locked_until'] as String?,
      createdAt: map['created_at']! as String,
      updatedAt: map['updated_at']! as String,
    );
  }

  Map<String, Object?> toMap() => <String, Object?>{
    'id': id,
    'pin_hash': pinHash,
    'pin_salt': pinSalt,
    'pin_set_at': pinSetAt,
    'biometrics_enabled': biometricsEnabled ? 1 : 0,
    'auto_lock_seconds': autoLockSeconds,
    'failed_attempts': failedAttempts,
    'locked_until': lockedUntil,
    'created_at': createdAt,
    'updated_at': updatedAt,
  };

  SecurityProfileModel copyWith({
    int? id,
    String? pinHash,
    String? pinSalt,
    String? pinSetAt,
    bool? biometricsEnabled,
    int? autoLockSeconds,
    int? failedAttempts,
    String? lockedUntil,
    String? updatedAt,
    bool clearPin = false,
  }) {
    return SecurityProfileModel(
      id: id ?? this.id,
      pinHash: clearPin ? null : pinHash ?? this.pinHash,
      pinSalt: clearPin ? null : pinSalt ?? this.pinSalt,
      pinSetAt: clearPin ? null : pinSetAt ?? this.pinSetAt,
      biometricsEnabled: biometricsEnabled ?? this.biometricsEnabled,
      autoLockSeconds: autoLockSeconds ?? this.autoLockSeconds,
      failedAttempts: failedAttempts ?? this.failedAttempts,
      lockedUntil: lockedUntil ?? this.lockedUntil,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SecurityProfileModel && mapEquals(other.toMap(), toMap());

  @override
  int get hashCode => mapHash(toMap());
}
