import '../enums/database_enums.dart';
import 'model_helpers.dart';

final class StepLogModel {
  const StepLogModel({
    this.id,
    required this.logDate,
    required this.steps,
    required this.distanceKm,
    required this.caloriesBurned,
    required this.source,
    required this.createdAt,
    required this.updatedAt,
  });

  factory StepLogModel.create({
    required String logDate,
    required int steps,
    required double distanceKm,
    required double caloriesBurned,
    required DataSource source,
  }) {
    final now = utcNowIso();
    return StepLogModel(
      logDate: logDate,
      steps: steps,
      distanceKm: distanceKm,
      caloriesBurned: caloriesBurned,
      source: source,
      createdAt: now,
      updatedAt: now,
    );
  }

  final int? id;
  final String logDate;
  final int steps;
  final double distanceKm;
  final double caloriesBurned;
  final DataSource source;
  final String createdAt;
  final String updatedAt;

  factory StepLogModel.fromMap(Map<String, Object?> map) => StepLogModel(
    id: map['id'] as int?,
    logDate: map['log_date']! as String,
    steps: map['steps']! as int,
    distanceKm: (map['distance_km']! as num).toDouble(),
    caloriesBurned: (map['calories_burned']! as num).toDouble(),
    source: enumFromName(
      DataSource.values,
      map['source']! as String,
      DataSource.manual,
    ),
    createdAt: map['created_at']! as String,
    updatedAt: map['updated_at']! as String,
  );

  Map<String, Object?> toMap() => <String, Object?>{
    'id': id,
    'log_date': logDate,
    'steps': steps,
    'distance_km': distanceKm,
    'calories_burned': caloriesBurned,
    'source': source.name,
    'created_at': createdAt,
    'updated_at': updatedAt,
  };

  StepLogModel copyWith({
    int? id,
    int? steps,
    double? distanceKm,
    double? caloriesBurned,
    DataSource? source,
    String? updatedAt,
  }) {
    return StepLogModel(
      id: id ?? this.id,
      logDate: logDate,
      steps: steps ?? this.steps,
      distanceKm: distanceKm ?? this.distanceKm,
      caloriesBurned: caloriesBurned ?? this.caloriesBurned,
      source: source ?? this.source,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is StepLogModel && mapEquals(other.toMap(), toMap());

  @override
  int get hashCode => mapHash(toMap());
}
