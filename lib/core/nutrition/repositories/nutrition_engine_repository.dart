import '../../database/enums/database_enums.dart';
import '../../database/models/model_helpers.dart';
import '../../database/models/nutrition_log_model.dart';
import '../../database/repositories/nutrition_log_repository.dart';
import '../models/nutrition_models.dart';

final class NutritionEngineRepository {
  const NutritionEngineRepository(this.logRepository);

  final NutritionLogRepository logRepository;

  Future<MealLog> createLog(MealLog log) async {
    final now = utcNowIso();
    final model = NutritionLogModel(<String, Object?>{
      'log_date': log.localDate,
      'meal_type': log.mealType.name,
      'food_name': log.foodName,
      'quantity': log.quantity,
      'quantity_unit': log.quantityUnit,
      'calories': log.calories,
      'protein_g': log.proteinG,
      'carbs_g': log.carbsG,
      'fat_g': log.fatG,
      'notes': log.notes,
      'created_at': log.createdAt ?? now,
      'updated_at': log.updatedAt ?? now,
      'deleted_at': null,
    });
    return _fromModel(await logRepository.create(model));
  }

  Future<List<MealLog>> getLogsForDate(String localDate) async {
    final models = await logRepository.getByDate(localDate);
    return models
        .where((model) => model.values['deleted_at'] == null)
        .map(_fromModel)
        .toList(growable: false);
  }

  Future<List<MealLog>> getLogsRange(String startDate, String endDate) async {
    final models = await logRepository.getRange(startDate, endDate);
    return models
        .where((model) => model.values['deleted_at'] == null)
        .map(_fromModel)
        .toList(growable: false);
  }

  MealLog _fromModel(NutritionLogModel model) {
    final values = model.values;
    return MealLog(
      id: values['id'] as int?,
      localDate: values['log_date']! as String,
      mealType: enumFromName(
        MealType.values,
        values['meal_type']! as String,
        MealType.custom,
      ),
      foodName: values['food_name']! as String,
      quantity: (values['quantity']! as num).toDouble(),
      quantityUnit: values['quantity_unit']! as String,
      macros: MacroSummary(
        calories: ((values['calories'] as num?) ?? 0).toDouble(),
        proteinG: ((values['protein_g'] as num?) ?? 0).toDouble(),
        carbsG: ((values['carbs_g'] as num?) ?? 0).toDouble(),
        fatG: ((values['fat_g'] as num?) ?? 0).toDouble(),
      ),
      notes: values['notes'] as String?,
      createdAt: values['created_at'] as String?,
      updatedAt: values['updated_at'] as String?,
    );
  }
}
