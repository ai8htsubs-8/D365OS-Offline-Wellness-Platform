import 'model_helpers.dart';

final class AchievementModel {
  const AchievementModel({
    this.id,
    required this.achievementKey,
    required this.title,
    required this.description,
    this.unlockedAt,
    required this.progressValue,
    required this.targetValue,
    required this.createdAt,
    required this.updatedAt,
  });

  final int? id;
  final String achievementKey;
  final String title;
  final String description;
  final String? unlockedAt;
  final double progressValue;
  final double targetValue;
  final String createdAt;
  final String updatedAt;

  factory AchievementModel.fromMap(Map<String, Object?> map) =>
      AchievementModel(
        id: map['id'] as int?,
        achievementKey: map['achievement_key']! as String,
        title: map['title']! as String,
        description: map['description']! as String,
        unlockedAt: map['unlocked_at'] as String?,
        progressValue: (map['progress_value']! as num).toDouble(),
        targetValue: (map['target_value']! as num).toDouble(),
        createdAt: map['created_at']! as String,
        updatedAt: map['updated_at']! as String,
      );

  Map<String, Object?> toMap() => <String, Object?>{
    'id': id,
    'achievement_key': achievementKey,
    'title': title,
    'description': description,
    'unlocked_at': unlockedAt,
    'progress_value': progressValue,
    'target_value': targetValue,
    'created_at': createdAt,
    'updated_at': updatedAt,
  };

  AchievementModel copyWith({
    int? id,
    String? unlockedAt,
    double? progressValue,
  }) {
    return AchievementModel(
      id: id ?? this.id,
      achievementKey: achievementKey,
      title: title,
      description: description,
      unlockedAt: unlockedAt ?? this.unlockedAt,
      progressValue: progressValue ?? this.progressValue,
      targetValue: targetValue,
      createdAt: createdAt,
      updatedAt: utcNowIso(),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AchievementModel && mapEquals(other.toMap(), toMap());

  @override
  int get hashCode => mapHash(toMap());
}
