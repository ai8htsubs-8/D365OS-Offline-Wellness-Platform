import '../knowledge/appearance_knowledge.dart';
import '../models/appearance_models.dart';

final class AppearanceValidator {
  const AppearanceValidator();

  void localDate(String value) {
    final valid = RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value);
    if (!valid) {
      throw ArgumentError('Appearance date must use yyyy-MM-dd');
    }
    final parts = value.split('-').map(int.parse).toList(growable: false);
    DateTime.utc(parts[0], parts[1], parts[2]);
  }

  void intervalDays(int value) {
    if (value <= 0 || value > 365) {
      throw ArgumentError('Appearance interval must be between 1 and 365 days');
    }
  }

  void routine({
    required String localDate,
    required AppearanceCategory category,
    required String action,
  }) {
    this.localDate(localDate);
    if (action.trim().isEmpty) {
      throw ArgumentError('Appearance action is required');
    }
    if (AppearanceKnowledgeBase.find(category, action) == null) {
      throw ArgumentError('Appearance routine is not in the knowledge base');
    }
  }

  void photo({
    required String localDate,
    required AppearancePhotoType photoType,
    required String filePath,
  }) {
    this.localDate(localDate);
    if (!AppearancePhotoType.values.contains(photoType)) {
      throw ArgumentError('Progress photo type is not supported');
    }
    if (filePath.trim().isEmpty) {
      throw ArgumentError('Progress photo path is required');
    }
    final lower = filePath.toLowerCase();
    if (lower.startsWith('http://') || lower.startsWith('https://')) {
      throw ArgumentError('Progress photos must use local file paths');
    }
  }
}
