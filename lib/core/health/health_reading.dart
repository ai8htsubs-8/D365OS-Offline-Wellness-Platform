import 'health_metric.dart';

final class HealthReading {
  const HealthReading({
    required this.id,
    required this.metric,
    required this.value,
    required this.unit,
    required this.recordedAt,
    required this.source,
    this.metadata = const <String, Object?>{},
  });

  final String id;
  final HealthMetric metric;
  final num value;
  final String unit;
  final DateTime recordedAt;
  final String source;
  final Map<String, Object?> metadata;

  @override
  bool operator ==(Object other) {
    return other is HealthReading &&
        other.id == id &&
        other.metric == metric &&
        other.value == value &&
        other.unit == unit &&
        other.recordedAt == recordedAt &&
        other.source == source;
  }

  @override
  int get hashCode => Object.hash(id, metric, value, unit, recordedAt, source);
}
