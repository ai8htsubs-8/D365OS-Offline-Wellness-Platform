import 'dart:convert';

import '../../database/models/model_helpers.dart';

enum AppearanceCategory {
  beard,
  buzzCut,
  scalp,
  skin,
  face,
  teeth,
  hands,
  feet,
  fragrance,
  clothing,
  confidence,
}

enum AppearancePhotoType { front, left, right, top, fullBody }

final class AppearanceRoutine {
  const AppearanceRoutine({
    required this.identifier,
    required this.title,
    required this.category,
    required this.action,
    required this.frequencyDays,
    required this.scoreWeight,
    required this.description,
  });

  final String identifier;
  final String title;
  final AppearanceCategory category;
  final String action;
  final int frequencyDays;
  final double scoreWeight;
  final String description;
}

final class AppearanceTask {
  const AppearanceTask({
    required this.localDate,
    required this.title,
    required this.category,
    required this.action,
    required this.description,
    required this.frequencyDays,
  });

  final String localDate;
  final String title;
  final AppearanceCategory category;
  final String action;
  final String description;
  final int frequencyDays;
}

final class AppearanceRoutineLog {
  const AppearanceRoutineLog({
    this.id,
    required this.localDate,
    required this.category,
    required this.action,
    this.completed = true,
    this.notes,
    this.createdAt,
    this.updatedAt,
  });

  final int? id;
  final String localDate;
  final AppearanceCategory category;
  final String action;
  final bool completed;
  final String? notes;
  final String? createdAt;
  final String? updatedAt;

  factory AppearanceRoutineLog.fromMap(Map<String, Object?> map) {
    return AppearanceRoutineLog(
      id: map['id'] as int?,
      localDate: map['log_date']! as String,
      category: _category(map['category'] as String?),
      action: map['action']! as String,
      completed: ((map['completed'] as num?)?.toInt() ?? 1) == 1,
      notes: map['notes'] as String?,
      createdAt: map['created_at'] as String?,
      updatedAt: map['updated_at'] as String?,
    );
  }

  Map<String, Object?> toMap() {
    final now = utcNowIso();
    return <String, Object?>{
      'id': id,
      'log_date': localDate,
      'category': category.name,
      'action': action,
      'completed': completed ? 1 : 0,
      'notes': notes,
      'created_at': createdAt ?? now,
      'updated_at': updatedAt ?? now,
    };
  }

  AppearanceRoutineLog copyWith({int? id, String? updatedAt}) {
    return AppearanceRoutineLog(
      id: id ?? this.id,
      localDate: localDate,
      category: category,
      action: action,
      completed: completed,
      notes: notes,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

final class BeardProfile {
  const BeardProfile({
    required this.score,
    this.lastTrimDate,
    this.lastLineUpDate,
    this.recommendations = const <String>[],
  });

  final double score;
  final String? lastTrimDate;
  final String? lastLineUpDate;
  final List<String> recommendations;
}

final class ScalpProfile {
  const ScalpProfile({
    required this.score,
    this.lastWashDate,
    this.lastMassageDate,
    this.warnings = const <String>[],
  });

  final double score;
  final String? lastWashDate;
  final String? lastMassageDate;
  final List<String> warnings;
}

final class SkinProfile {
  const SkinProfile({
    required this.score,
    this.lastFaceWashDate,
    this.lastSunscreenDate,
    this.warnings = const <String>[],
  });

  final double score;
  final String? lastFaceWashDate;
  final String? lastSunscreenDate;
  final List<String> warnings;
}

final class BuzzCutSchedule {
  const BuzzCutSchedule({
    this.lastCutDate,
    required this.recommendedIntervalDays,
    this.nextCutDate,
    required this.isOverdue,
    required this.daysOverdue,
    required this.daysUntilDue,
  });

  final String? lastCutDate;
  final int recommendedIntervalDays;
  final String? nextCutDate;
  final bool isOverdue;
  final int daysOverdue;
  final int daysUntilDue;

  factory BuzzCutSchedule.fromJson(Map<String, Object?> json) {
    return BuzzCutSchedule(
      lastCutDate: json['lastCutDate'] as String?,
      recommendedIntervalDays:
          (json['recommendedIntervalDays'] as num?)?.toInt() ?? 14,
      nextCutDate: json['nextCutDate'] as String?,
      isOverdue: json['isOverdue'] as bool? ?? false,
      daysOverdue: (json['daysOverdue'] as num?)?.toInt() ?? 0,
      daysUntilDue: (json['daysUntilDue'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'lastCutDate': lastCutDate,
    'recommendedIntervalDays': recommendedIntervalDays,
    'nextCutDate': nextCutDate,
    'isOverdue': isOverdue,
    'daysOverdue': daysOverdue,
    'daysUntilDue': daysUntilDue,
  };
}

final class AppearanceProgressPhoto {
  const AppearanceProgressPhoto({
    this.id,
    required this.localDate,
    required this.photoType,
    required this.filePath,
    this.notes,
    this.createdAt,
    this.updatedAt,
  });

  final int? id;
  final String localDate;
  final AppearancePhotoType photoType;
  final String filePath;
  final String? notes;
  final String? createdAt;
  final String? updatedAt;

  factory AppearanceProgressPhoto.fromMap(Map<String, Object?> map) {
    return AppearanceProgressPhoto(
      id: map['id'] as int?,
      localDate: map['photo_date']! as String,
      photoType: _photoType(map['photo_type'] as String?),
      filePath: map['file_path']! as String,
      notes: map['notes'] as String?,
      createdAt: map['created_at'] as String?,
      updatedAt: map['updated_at'] as String?,
    );
  }

  Map<String, Object?> toMap() {
    final now = utcNowIso();
    return <String, Object?>{
      'id': id,
      'photo_date': localDate,
      'photo_type': photoType.name,
      'file_path': filePath,
      'notes': notes,
      'created_at': createdAt ?? now,
      'updated_at': updatedAt ?? now,
    };
  }

  AppearanceProgressPhoto copyWith({
    int? id,
    String? filePath,
    String? notes,
    String? updatedAt,
  }) {
    return AppearanceProgressPhoto(
      id: id ?? this.id,
      localDate: localDate,
      photoType: photoType,
      filePath: filePath ?? this.filePath,
      notes: notes ?? this.notes,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

final class ProgressPhotoSession {
  const ProgressPhotoSession({
    required this.localDate,
    required this.photos,
  });

  final String localDate;
  final List<AppearanceProgressPhoto> photos;
}

final class AppearanceRecommendation {
  const AppearanceRecommendation({
    required this.title,
    required this.message,
    this.priority = 1,
  });

  final String title;
  final String message;
  final int priority;

  factory AppearanceRecommendation.fromJson(Map<String, Object?> json) {
    return AppearanceRecommendation(
      title: json['title'] as String? ?? 'Appearance',
      message: json['message'] as String? ?? '',
      priority: (json['priority'] as num?)?.toInt() ?? 1,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'title': title,
    'message': message,
    'priority': priority,
  };
}

final class AppearanceWarning {
  const AppearanceWarning({
    required this.title,
    required this.message,
    this.source = 'appearance',
    this.priority = 1,
  });

  final String title;
  final String message;
  final String source;
  final int priority;

  factory AppearanceWarning.fromJson(Map<String, Object?> json) {
    return AppearanceWarning(
      title: json['title'] as String? ?? 'Appearance warning',
      message: json['message'] as String? ?? '',
      source: json['source'] as String? ?? 'appearance',
      priority: (json['priority'] as num?)?.toInt() ?? 1,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'title': title,
    'message': message,
    'source': source,
    'priority': priority,
  };
}

final class AppearanceScore {
  const AppearanceScore({
    required this.overall,
    required this.routineCompletion,
    required this.consistency,
    required this.photoCompliance,
    required this.buzzCut,
    required this.beard,
    required this.skinRoutineCompletion,
    required this.scalpRoutineCompletion,
  });

  final double overall;
  final double routineCompletion;
  final double consistency;
  final double photoCompliance;
  final double buzzCut;
  final double beard;
  final double skinRoutineCompletion;
  final double scalpRoutineCompletion;
}

final class AppearanceGoal {
  const AppearanceGoal({
    required this.title,
    required this.category,
    required this.target,
  });

  final String title;
  final AppearanceCategory category;
  final String target;
}

final class AppearanceSnapshot {
  const AppearanceSnapshot({
    this.id,
    required this.localDate,
    required this.score,
    required this.beardProfile,
    required this.buzzCutSchedule,
    required this.skinProfile,
    required this.scalpProfile,
    required this.progressPhotoSession,
    required this.recommendations,
    required this.warnings,
    this.createdAt,
    this.updatedAt,
  });

  final int? id;
  final String localDate;
  final AppearanceScore score;
  final BeardProfile beardProfile;
  final BuzzCutSchedule buzzCutSchedule;
  final SkinProfile skinProfile;
  final ScalpProfile scalpProfile;
  final ProgressPhotoSession progressPhotoSession;
  final List<AppearanceRecommendation> recommendations;
  final List<AppearanceWarning> warnings;
  final String? createdAt;
  final String? updatedAt;

  factory AppearanceSnapshot.fromMap(Map<String, Object?> map) {
    final schedule = _decodeObject(map['buzz_cut_schedule_json'] as String?);
    return AppearanceSnapshot(
      id: map['id'] as int?,
      localDate: map['snapshot_date']! as String,
      score: AppearanceScore(
        overall: _double(map['overall_appearance_score']),
        routineCompletion: _double(map['routine_completion_score']),
        consistency: _double(map['consistency_score']),
        photoCompliance: _double(map['photo_compliance_score']),
        buzzCut: _double(map['buzz_cut_score']),
        beard: _double(map['beard_score']),
        skinRoutineCompletion: _double(map['skin_score']),
        scalpRoutineCompletion: _double(map['scalp_score']),
      ),
      beardProfile: BeardProfile(score: _double(map['beard_score'])),
      buzzCutSchedule: BuzzCutSchedule.fromJson(schedule),
      skinProfile: SkinProfile(score: _double(map['skin_score'])),
      scalpProfile: ScalpProfile(score: _double(map['scalp_score'])),
      progressPhotoSession: ProgressPhotoSession(
        localDate: map['snapshot_date']! as String,
        photos: const <AppearanceProgressPhoto>[],
      ),
      recommendations: _decodeRecommendations(
        map['recommendations_json'] as String?,
      ),
      warnings: _decodeWarnings(map['warnings_json'] as String?),
      createdAt: map['created_at'] as String?,
      updatedAt: map['updated_at'] as String?,
    );
  }

  Map<String, Object?> toMap() {
    final now = utcNowIso();
    return <String, Object?>{
      'id': id,
      'snapshot_date': localDate,
      'overall_appearance_score': score.overall,
      'beard_score': score.beard,
      'buzz_cut_score': score.buzzCut,
      'skin_score': score.skinRoutineCompletion,
      'scalp_score': score.scalpRoutineCompletion,
      'photo_compliance_score': score.photoCompliance,
      'routine_completion_score': score.routineCompletion,
      'consistency_score': score.consistency,
      'buzz_cut_schedule_json': jsonEncode(buzzCutSchedule.toJson()),
      'warnings_json': jsonEncode(
        warnings.map((warning) => warning.toJson()).toList(growable: false),
      ),
      'recommendations_json': jsonEncode(
        recommendations
            .map((recommendation) => recommendation.toJson())
            .toList(growable: false),
      ),
      'created_at': createdAt ?? now,
      'updated_at': updatedAt ?? now,
    };
  }

  AppearanceSnapshot copyWith({int? id, String? updatedAt}) {
    return AppearanceSnapshot(
      id: id ?? this.id,
      localDate: localDate,
      score: score,
      beardProfile: beardProfile,
      buzzCutSchedule: buzzCutSchedule,
      skinProfile: skinProfile,
      scalpProfile: scalpProfile,
      progressPhotoSession: progressPhotoSession,
      recommendations: recommendations,
      warnings: warnings,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

AppearanceCategory _category(String? value) {
  return AppearanceCategory.values.firstWhere(
    (item) => item.name == value,
    orElse: () => AppearanceCategory.face,
  );
}

AppearancePhotoType _photoType(String? value) {
  return AppearancePhotoType.values.firstWhere(
    (item) => item.name == value,
    orElse: () => AppearancePhotoType.front,
  );
}

double _double(Object? value) => (value! as num).toDouble();

Map<String, Object?> _decodeObject(String? value) {
  if (value == null || value.isEmpty) {
    return <String, Object?>{};
  }
  return (jsonDecode(value) as Map<String, dynamic>).cast<String, Object?>();
}

List<AppearanceRecommendation> _decodeRecommendations(String? value) {
  if (value == null || value.isEmpty) {
    return const <AppearanceRecommendation>[];
  }
  return List<AppearanceRecommendation>.unmodifiable(
    (jsonDecode(value) as List<Object?>).cast<Map<String, dynamic>>().map(
      (item) => AppearanceRecommendation.fromJson(item),
    ),
  );
}

List<AppearanceWarning> _decodeWarnings(String? value) {
  if (value == null || value.isEmpty) {
    return const <AppearanceWarning>[];
  }
  return List<AppearanceWarning>.unmodifiable(
    (jsonDecode(value) as List<Object?>).cast<Map<String, dynamic>>().map(
      (item) => AppearanceWarning.fromJson(item),
    ),
  );
}
