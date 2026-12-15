import '../exceptions/result.dart';
import 'rule.dart';

abstract interface class RuleRepository {
  Future<Result<List<Rule>>> loadRules();
}
