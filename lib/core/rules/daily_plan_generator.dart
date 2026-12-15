import '../exceptions/result.dart';
import 'recommendation.dart';
import 'rule.dart';
import 'rule_engine.dart';

final class DailyPlan {
  const DailyPlan({required this.generatedAt, required this.recommendations});

  final DateTime generatedAt;
  final List<Recommendation> recommendations;
}

final class DailyPlanGenerator {
  const DailyPlanGenerator({required this.ruleEngine});

  final RuleEngine ruleEngine;

  Future<Result<DailyPlan>> generate(RuleContext context) async {
    final evaluated = await ruleEngine.evaluateSafely(context);
    return evaluated.when(
      success: (results) {
        final recommendations =
            results.expand((result) => result.recommendations).toList()..sort(
              (left, right) =>
                  left.priority.rank.compareTo(right.priority.rank),
            );
        return Result<DailyPlan>.success(
          DailyPlan(
            generatedAt: context.now,
            recommendations: List<Recommendation>.unmodifiable(recommendations),
          ),
        );
      },
      failure: Result<DailyPlan>.failure,
    );
  }
}
