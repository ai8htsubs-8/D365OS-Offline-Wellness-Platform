import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/enums/database_enums.dart';
import '../../../../core/nutrition/nutrition.dart';
import '../../../../core/theme/app_theme.dart';
import '../widgets/dashboard_widgets.dart';

final class NutritionPage extends ConsumerStatefulWidget {
  const NutritionPage({super.key});

  @override
  ConsumerState<NutritionPage> createState() => _NutritionPageState();
}

final class _NutritionPageState extends ConsumerState<NutritionPage> {
  String? _busyFood;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(nutritionSummaryProvider);
    return state.when(
      data: (summary) => _NutritionScrollView(
        slivers: <Widget>[
          SliverToBoxAdapter(child: _todaySection(summary)),
          SliverToBoxAdapter(child: _mealsSection(summary.template)),
          SliverToBoxAdapter(child: _targetsSection(summary)),
          SliverToBoxAdapter(child: _scoreSection(summary)),
          SliverToBoxAdapter(child: _recommendationsSection(summary)),
          SliverToBoxAdapter(child: _warningsSection(summary)),
          SliverToBoxAdapter(child: _mealLogSection(summary)),
          SliverToBoxAdapter(child: _quickAddSection()),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),
        ],
      ),
      loading: () => const LoadingWidget(),
      error: (error, stackTrace) => ErrorStateWidget(
        message: error.toString(),
        onRetry: () => ref.invalidate(nutritionSummaryProvider),
      ),
    );
  }

  Widget _todaySection(NutritionSummary summary) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SectionHeader(
          title: 'Today\'s Nutrition',
          trailing: StatusChip(
            label: summary.localDate,
            icon: Icons.calendar_today_outlined,
          ),
        ),
        _NutritionGrid(
          children: <Widget>[
            _MetricTile(
              title: 'Calories',
              value: summary.macros.calories.toStringAsFixed(0),
              helper: 'Target ${summary.target.calories.toStringAsFixed(0)}',
              icon: Icons.local_fire_department_outlined,
            ),
            _MetricTile(
              title: 'Protein',
              value: '${summary.macros.proteinG.toStringAsFixed(1)} g',
              helper: 'Target ${summary.target.proteinG.toStringAsFixed(0)} g',
              icon: Icons.egg_alt_outlined,
            ),
            _MetricTile(
              title: 'Meals',
              value: '${summary.mealCount}',
              helper: 'Target ${summary.target.meals}',
              icon: Icons.restaurant_outlined,
            ),
            _MetricTile(
              title: 'Water relationship',
              value: '${summary.hydrationRecommendation.targetWaterMl} ml',
              helper: 'Nutrition-adjusted target',
              icon: Icons.water_drop_outlined,
            ),
          ],
        ),
      ],
    );
  }

  Widget _mealsSection(MealTemplate? template) {
    final selected =
        template ?? NutritionMealTemplates.byIdentifier('maintenance');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SectionHeader(
          title: 'Meals',
          trailing: StatusChip(
            label: selected.title,
            icon: Icons.assignment_turned_in_outlined,
          ),
        ),
        _NutritionGrid(
          children: <Widget>[
            for (final meal in selected.meals)
              _MetricTile(
                title: meal.title,
                value: meal.foods.map((food) => food.name).join(', '),
                helper: _mealTypeLabel(meal.mealType),
                icon: Icons.restaurant_menu_outlined,
              ),
          ],
        ),
      ],
    );
  }

  Widget _targetsSection(NutritionSummary summary) {
    final target = summary.target;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SectionHeader(title: 'Today\'s Targets'),
        _NutritionGrid(
          children: <Widget>[
            _MetricTile(
              title: 'Calories',
              value: target.calories.toStringAsFixed(0),
              helper: 'Configurable target',
              icon: Icons.track_changes_outlined,
            ),
            _MetricTile(
              title: 'Protein',
              value: '${target.proteinG.toStringAsFixed(0)} g',
              helper: 'Workout-aware target',
              icon: Icons.fitness_center_outlined,
            ),
            _MetricTile(
              title: 'Carbs',
              value: '${target.carbsG.toStringAsFixed(0)} g',
              helper: 'Energy support',
              icon: Icons.grain_outlined,
            ),
            _MetricTile(
              title: 'Fat',
              value: '${target.fatG.toStringAsFixed(0)} g',
              helper: 'Hormone and satiety support',
              icon: Icons.spa_outlined,
            ),
            _MetricTile(
              title: 'Meals',
              value: target.meals.toString(),
              helper: 'Daily structure',
              icon: Icons.event_note_outlined,
            ),
            _MetricTile(
              title: 'Water',
              value: '${target.waterMl} ml',
              helper: 'Base hydration',
              icon: Icons.water_outlined,
            ),
          ],
        ),
      ],
    );
  }

  Widget _scoreSection(NutritionSummary summary) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SectionHeader(title: 'Nutrition Score'),
        _NutritionGrid(
          children: <Widget>[
            ProgressCard(
              title: 'Mission support',
              value: summary.score / 100,
              label: 'Protein, calories, meals, and macro balance.',
              icon: Icons.insights_outlined,
            ),
            ProgressCard(
              title: 'Protein completion',
              value: summary.proteinCompletionPercent,
              label: 'Recovery and transformation readiness.',
              icon: Icons.bolt_outlined,
            ),
            ProgressCard(
              title: 'Calorie completion',
              value: summary.calorieCompletionPercent,
              label: 'Energy available for today.',
              icon: Icons.speed_outlined,
            ),
          ],
        ),
      ],
    );
  }

  Widget _recommendationsSection(NutritionSummary summary) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SectionHeader(title: 'Recommendations'),
        if (summary.recommendations.isEmpty)
          const EmptyStateWidget(
            title: 'No nutrition recommendations',
            message: 'Today is aligned with the configured targets.',
          )
        else
          _NutritionGrid(
            children: <Widget>[
              for (final item in summary.recommendations)
                _MetricTile(
                  title: item.title,
                  value: item.message,
                  helper: 'Priority ${item.priority + 1}',
                  icon: Icons.tips_and_updates_outlined,
                ),
              _MetricTile(
                title: summary.hydrationRecommendation.title,
                value: summary.hydrationRecommendation.message,
                helper: 'Water relationship',
                icon: Icons.water_drop_outlined,
              ),
            ],
          ),
      ],
    );
  }

  Widget _warningsSection(NutritionSummary summary) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SectionHeader(title: 'Warnings'),
        if (summary.warnings.isEmpty)
          const EmptyStateWidget(
            title: 'No nutrition warnings',
            message: 'No immediate nutrition risk was detected.',
          )
        else
          _NutritionGrid(
            children: <Widget>[
              for (final warning in summary.warnings)
                _MetricTile(
                  title: warning.title,
                  value: warning.message,
                  helper: 'Service validation',
                  icon: Icons.warning_amber_outlined,
                ),
            ],
          ),
      ],
    );
  }

  Widget _mealLogSection(NutritionSummary summary) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SectionHeader(title: 'Meal Log'),
        if (summary.logs.isEmpty)
          const EmptyStateWidget(
            title: 'No meals logged',
            message: 'Quick Add records meals into local nutrition logs.',
          )
        else
          _NutritionGrid(
            children: <Widget>[
              for (final log in summary.logs)
                _MetricTile(
                  title: log.foodName,
                  value:
                      '${log.quantity.toStringAsFixed(log.quantity == log.quantity.roundToDouble() ? 0 : 1)} ${log.quantityUnit}',
                  helper:
                      '${_mealTypeLabel(log.mealType)} - ${log.calories.toStringAsFixed(0)} kcal - ${log.proteinG.toStringAsFixed(1)} g protein',
                  icon: Icons.receipt_long_outlined,
                ),
            ],
          ),
      ],
    );
  }

  Widget _quickAddSection() {
    final foods = ref.watch(nutritionQuickFoodsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SectionHeader(title: 'Quick Add'),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: <Widget>[
            for (final food in foods)
              ActionChip(
                avatar: _busyFood == food.name
                    ? const SizedBox.square(
                        dimension: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.add, size: AppIconSizes.sm),
                label: Text(food.name),
                onPressed: _busyFood == null ? () => _quickAdd(food) : null,
              ),
          ],
        ),
      ],
    );
  }

  Future<void> _quickAdd(FoodDefinition food) async {
    setState(() => _busyFood = food.name);
    try {
      await ref
          .read(nutritionQuickLogControllerProvider)
          .quickAdd(foodName: food.name);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${food.name} added to nutrition log')),
        );
      }
    } on ArgumentError catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error.message?.toString() ?? error.toString()),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _busyFood = null);
      }
    }
  }
}

final class _NutritionScrollView extends StatelessWidget {
  const _NutritionScrollView({required this.slivers});

  final List<Widget> slivers;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      key: const PageStorageKey<String>('nutrition-page'),
      slivers: <Widget>[
        SliverPadding(
          padding: const EdgeInsets.all(AppSpacing.md),
          sliver: SliverConstrainedCrossAxis(
            maxExtent: 980,
            sliver: SliverMainAxisGroup(slivers: slivers),
          ),
        ),
      ],
    );
  }
}

final class _NutritionGrid extends StatelessWidget {
  const _NutritionGrid({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 760
            ? 3
            : constraints.maxWidth >= 520
            ? 2
            : 1;
        final width =
            (constraints.maxWidth - ((columns - 1) * AppSpacing.sm)) / columns;
        return Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: <Widget>[
            for (final child in children) SizedBox(width: width, child: child),
          ],
        );
      },
    );
  }
}

final class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.title,
    required this.value,
    required this.helper,
    required this.icon,
  });

  final String title;
  final String value;
  final String helper;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      elevation: AppElevation.sm,
      color: scheme.surfaceContainerHighest.withValues(alpha: 0.68),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.45)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(icon, size: AppIconSizes.md),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(value, style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: AppSpacing.xs),
            Text(helper, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}

String _mealTypeLabel(MealType type) {
  return switch (type) {
    MealType.breakfast => 'Breakfast',
    MealType.lunch => 'Lunch',
    MealType.dinner => 'Dinner',
    MealType.snack => 'Snack',
    MealType.tea => 'Tea',
    MealType.custom => 'Custom',
  };
}
