import '../knowledge/recovery_knowledge.dart';
import '../models/recovery_models.dart';

final class RecoveryValidator {
  const RecoveryValidator();

  void localDate(String localDate) {
    final valid = RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(localDate);
    if (!valid) {
      throw ArgumentError('Recovery date must use yyyy-MM-dd.');
    }
  }

  void score(double score, String label) {
    if (score.isNaN || score < 0 || score > 100) {
      throw ArgumentError('$label must be between 0 and 100.');
    }
  }

  void status(RecoveryStatus status) {
    if (!RecoveryStatus.values.contains(status)) {
      throw ArgumentError('Recovery status is not supported.');
    }
  }

  void factorWeights(List<RecoveryTarget> targets) {
    final total = targets.fold<double>(0, (sum, item) => sum + item.weight);
    if ((total - 1).abs() > 0.0001) {
      throw ArgumentError('Recovery factor weights must sum to 1.0.');
    }
  }

  void snapshot(RecoverySnapshot snapshot) {
    localDate(snapshot.localDate);
    score(snapshot.score.overall, 'Recovery score');
    score(snapshot.score.readiness, 'Recovery readiness');
    score(snapshot.score.risk, 'Recovery risk');
    score(snapshot.score.consistency, 'Recovery consistency');
    score(snapshot.score.momentum, 'Recovery momentum');
    status(snapshot.status);
    status(snapshot.category);
    factorWeights(RecoveryKnowledgeBase.targets);
    for (final factor in snapshot.factors) {
      score(factor.score, factor.label);
    }
  }
}
