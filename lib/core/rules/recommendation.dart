enum RecommendationType { action, insight, reminder, warning }

enum RecommendationPriority {
  urgent(0),
  high(1),
  medium(2),
  low(3);

  const RecommendationPriority(this.rank);

  final int rank;
}

final class Recommendation {
  const Recommendation({
    required this.id,
    required this.title,
    required this.type,
    required this.priority,
    required this.createdAt,
    this.description,
    this.metadata = const <String, Object?>{},
  });

  final String id;
  final String title;
  final String? description;
  final RecommendationType type;
  final RecommendationPriority priority;
  final DateTime createdAt;
  final Map<String, Object?> metadata;
}
