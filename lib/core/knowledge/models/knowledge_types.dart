part of 'knowledge_models.dart';

enum KnowledgeCategory {
  hydration,
  movement,
  workout,
  nutrition,
  recovery,
  appearance,
  grooming,
  scalp,
  sleep,
  smoking,
  measurement,
  reflection,
  discipline,
}

enum KnowledgeFrequency { daily, weekly, monthly, phase, asNeeded }

enum KnowledgePriority { low, normal, high, critical }

enum ScoreCategory {
  discipline,
  movement,
  fitness,
  nutrition,
  recovery,
  appearance,
  consistency,
  overall,
}

enum RuleTrigger {
  sleepLow,
  workoutMissed,
  smokingIncreased,
  hydrationLow,
  streakBroken,
  phaseChanged,
  sunday,
  progressExcellent,
}

enum TaskTemplateSource { habit, routine, phase, mission }

final class KnowledgeValidationIssue {
  const KnowledgeValidationIssue({required this.code, required this.message});

  final String code;
  final String message;

  Map<String, Object?> toJson() => <String, Object?>{
    'code': code,
    'message': message,
  };

  factory KnowledgeValidationIssue.fromJson(Map<String, Object?> json) {
    return KnowledgeValidationIssue(
      code: json['code']! as String,
      message: json['message']! as String,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is KnowledgeValidationIssue &&
      other.code == code &&
      other.message == message;

  @override
  int get hashCode => Object.hash(code, message);
}

final class KnowledgeValidationResult {
  KnowledgeValidationResult({required List<KnowledgeValidationIssue> issues})
    : issues = List.unmodifiable(issues);

  factory KnowledgeValidationResult.valid() {
    return KnowledgeValidationResult(
      issues: const <KnowledgeValidationIssue>[],
    );
  }

  factory KnowledgeValidationResult.invalid(
    Iterable<KnowledgeValidationIssue> issues,
  ) {
    return KnowledgeValidationResult(issues: issues.toList(growable: false));
  }

  final List<KnowledgeValidationIssue> issues;

  bool get isValid => issues.isEmpty;

  KnowledgeValidationResult merge(KnowledgeValidationResult other) {
    return KnowledgeValidationResult(
      issues: <KnowledgeValidationIssue>[...issues, ...other.issues],
    );
  }
}

T _enumValue<T extends Enum>(List<T> values, Object? value, T fallback) {
  if (value == null) {
    return fallback;
  }
  return values.firstWhere(
    (item) => item.name == value,
    orElse: () => fallback,
  );
}

List<String> _stringList(Object? value) {
  return List<String>.unmodifiable(
    (value as List<Object?>? ?? const <Object?>[]).cast<String>(),
  );
}

double _doubleValue(Object? value) => (value as num?)?.toDouble() ?? 0;

int _intValue(Object? value) => (value as num?)?.toInt() ?? 0;

bool _jsonEquals(Map<String, Object?> left, Map<String, Object?> right) {
  return left.toString() == right.toString();
}

int _jsonHash(Map<String, Object?> value) => value.toString().hashCode;

void _required(
  String value,
  String code,
  String label,
  List<KnowledgeValidationIssue> issues,
) {
  if (value.trim().isEmpty) {
    issues.add(
      KnowledgeValidationIssue(code: code, message: '$label is required.'),
    );
  }
}

KnowledgeValidationResult _basicValidation({
  required String identifier,
  required String title,
  required String identifierCode,
  required String titleCode,
}) {
  final issues = <KnowledgeValidationIssue>[];
  _required(identifier, identifierCode, 'Identifier', issues);
  _required(title, titleCode, 'Title', issues);
  return KnowledgeValidationResult.invalid(issues);
}
