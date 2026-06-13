import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../models/recipe.dart';
import '../../providers/meal_provider.dart';
import '../../providers/shop_provider.dart';
import '../../widgets/app_toast.dart';

class RecipeDetailScreen extends StatelessWidget {
  final String recipeId;

  const RecipeDetailScreen({super.key, required this.recipeId});

  @override
  Widget build(BuildContext context) {
    final meal = context.watch<MealProvider>();
    final shop = context.watch<ShopProvider>();
    final recipe = meal.findRecipe(recipeId);

    if (recipe == null) {
      return Scaffold(appBar: AppBar(), body: const Center(child: Text('Not found')));
    }

    final lang = AppStrings.languageCodeOf(context);

    return Scaffold(
      appBar: AppBar(title: Text(recipe.localizedName(lang))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Center(
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Center(child: Text(recipe.emoji, style: const TextStyle(fontSize: 42))),
            ),
          ),
          const SizedBox(height: 16),
          Text(recipe.localizedName(lang), textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              _InfoChip(Icons.schedule, AppStrings.t(context, 'prepTime', {'min': recipe.prepMinutes.toString()})),
              _InfoChip(Icons.restaurant, AppStrings.t(context, 'servings', {'count': recipe.servings.toString()})),
              if (shop.hasNutritionInfo)
                _InfoChip(Icons.local_fire_department_outlined, AppStrings.t(context, 'calories', {'kcal': recipe.calories.toString()}))
              else
                _InfoChip(Icons.lock_outline, AppStrings.t(context, 'nutritionLocked')),
            ],
          ),
          const SizedBox(height: 24),
          Text(AppStrings.t(context, 'ingredients'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          const SizedBox(height: 10),
          ...recipe.localizedIngredients(lang).map((i) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('• ', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w900)),
                    Expanded(child: Text(i)),
                  ],
                ),
              )),
          const SizedBox(height: 20),
          Text(AppStrings.t(context, 'steps'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          const SizedBox(height: 10),
          ...recipe.localizedSteps(lang).asMap().entries.map((e) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: AppColors.primary,
                      child: Text('${e.key + 1}', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text(e.value)),
                  ],
                ),
              )),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => _addToPlan(context, recipe.id),
            icon: const Icon(Icons.calendar_today_outlined),
            label: Text(AppStrings.t(context, 'addToPlan')),
          ),
        ],
      ),
    );
  }

  Future<void> _addToPlan(BuildContext context, String recipeId) async {
    final meal = context.read<MealProvider>();
    final plan = meal.currentPlan;
    if (plan == null) return;

    final day = await showModalBottomSheet<int>(
      context: context,
      builder: (ctx) => _DayPicker(),
    );
    if (day == null || !context.mounted) return;

    final slot = await showModalBottomSheet<MealSlot>(
      context: context,
      builder: (ctx) => _SlotPicker(),
    );
    if (slot == null || !context.mounted) return;

    await meal.assignMeal(day, slot, recipeId);
    AppToast.show(context, title: AppStrings.t(context, 'recipeAdded'));
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip(this.icon, this.label);

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 16, color: AppColors.primary),
      label: Text(label, style: const TextStyle(fontSize: 12)),
      backgroundColor: AppColors.surfaceVariant,
      side: BorderSide.none,
    );
  }
}

class _DayPicker extends StatelessWidget {
  static const _keys = ['dayMon', 'dayTue', 'dayWed', 'dayThu', 'dayFri', 'daySat', 'daySun'];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(AppStrings.t(context, 'selectDay'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(7, (i) {
                return ActionChip(
                  label: Text(AppStrings.t(context, _keys[i])),
                  onPressed: () => Navigator.pop(context, i),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _SlotPicker extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final slots = [
      (MealSlot.breakfast, 'breakfast'),
      (MealSlot.lunch, 'lunch'),
      (MealSlot.dinner, 'dinner'),
    ];

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(AppStrings.t(context, 'selectSlot'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            ...slots.map((s) => ListTile(
                  title: Text(AppStrings.t(context, s.$2)),
                  onTap: () => Navigator.pop(context, s.$1),
                )),
          ],
        ),
      ),
    );
  }
}
