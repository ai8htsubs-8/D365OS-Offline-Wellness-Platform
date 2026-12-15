import '../models/knowledge_models.dart';

final List<MealTemplate> mealTemplates = <MealTemplate>[
  MealTemplate(
    identifier: 'protein_breakfast',
    title: 'Protein Breakfast',
    description: 'A breakfast pattern that anchors protein early.',
    mealType: 'breakfast',
    proteinGrams: 35,
    calories: 450,
  ),
  MealTemplate(
    identifier: 'lean_dinner',
    title: 'Lean Dinner',
    description: 'A simple dinner pattern built around protein and vegetables.',
    mealType: 'dinner',
    proteinGrams: 45,
    calories: 650,
  ),
];
