import 'recommendation.dart';

enum RulePriority {
  critical(0),
  high(1),
  medium(2),
  low(3);

  const RulePriority(this.rank);

  final int rank;
}

enum RuleCategory { system, security, schedule, notification, health, backup }

abstract class Rule {
  const Rule({
    required this.id,
    required this.category,
    required this.priority,
  });

  final String id;
  final RuleCategory category;
  final RulePriority priority;

  Future<RuleResult> evaluate(RuleContext context);
}

final class RuleResult {
  const RuleResult._({
    required this.ruleId,
    required this.matched,
    required this.recommendations,
    this.message,
  });

  factory RuleResult.matched({
    required String ruleId,
    List<Recommendation> recommendations = const <Recommendation>[],
    String? message,
  }) {
    return RuleResult._(
      ruleId: ruleId,
      matched: true,
      recommendations: List<Recommendation>.unmodifiable(recommendations),
      message: message,
    );
  }

  factory RuleResult.unmatched({required String ruleId, String? message}) {
    return RuleResult._(
      ruleId: ruleId,
      matched: false,
      recommendations: const <Recommendation>[],
      message: message,
    );
  }

  final String ruleId;
  final bool matched;
  final List<Recommendation> recommendations;
  final String? message;
}

final class RuleContext {
  const RuleContext({required this.now, required this.facts});

  final DateTime now;
  final Map<String, Object?> facts;

  T? fact<T>(String key) {
    final value = facts[key];
    return value is T ? value : null;
  }
}
