import '../exceptions/failure.dart';
import '../exceptions/result.dart';
import 'rule.dart';

final class RuleEngine {
  RuleEngine({required Iterable<Rule> rules})
    : _rules = List<Rule>.unmodifiable(rules);

  final List<Rule> _rules;

  List<Rule> get rules => _rules;

  Future<List<RuleResult>> evaluate(RuleContext context) async {
    final orderedRules = List<Rule>.of(
      _rules,
    )..sort((left, right) => left.priority.rank.compareTo(right.priority.rank));
    final results = <RuleResult>[];
    for (final rule in orderedRules) {
      results.add(await rule.evaluate(context));
    }
    return List<RuleResult>.unmodifiable(results);
  }

  Future<Result<List<RuleResult>>> evaluateSafely(RuleContext context) async {
    try {
      return Result<List<RuleResult>>.success(await evaluate(context));
    } on Object catch (error) {
      return Result<List<RuleResult>>.failure(
        UnknownFailure(message: 'Rule evaluation failed', cause: error),
      );
    }
  }
}
