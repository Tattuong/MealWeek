import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../models/recipe.dart';
import '../../providers/meal_provider.dart';
import '../../providers/shop_provider.dart';
import 'recipe_detail_screen.dart';

class RecipesScreen extends StatefulWidget {
  final bool embedded;

  const RecipesScreen({super.key, this.embedded = false});

  @override
  State<RecipesScreen> createState() => _RecipesScreenState();
}

class _RecipesScreenState extends State<RecipesScreen> {
  String _query = '';
  String _category = 'all';

  @override
  Widget build(BuildContext context) {
    final meal = context.watch<MealProvider>();
    final shop = context.watch<ShopProvider>();
    var list = meal.searchRecipes(_query, languageCode: AppStrings.languageCodeOf(context));
    if (_category != 'all') {
      list = list.where((r) => r.category == _category).toList();
    }

    final content = Column(
      children: [
        if (!widget.embedded)
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
            child: Row(
              children: [
                IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back_rounded)),
                Expanded(child: Text(AppStrings.t(context, 'recipesTitle'), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800))),
              ],
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: TextField(
            decoration: InputDecoration(
              hintText: AppStrings.t(context, 'searchRecipes'),
              prefixIcon: const Icon(Icons.search_rounded),
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        const SizedBox(height: 10),
        _CategoryChips(selected: _category, onSelect: (c) => setState(() => _category = c)),
        Expanded(
          child: meal.isLoading
              ? const Center(child: CircularProgressIndicator())
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                  itemCount: list.length,
                  itemBuilder: (_, i) {
                    final recipe = list[i];
                    return _RecipeCard(recipe: recipe, showNutrition: shop.hasNutritionInfo);
                  },
                ),
        ),
      ],
    );

    if (widget.embedded) return SafeArea(child: content);
    return Scaffold(body: content);
  }
}

class _CategoryChips extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onSelect;

  const _CategoryChips({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final cats = [
      ('all', 'allCategories'),
      ('breakfast', 'catBreakfast'),
      ('lunch', 'catLunch'),
      ('dinner', 'catDinner'),
      ('snack', 'catSnack'),
    ];

    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: cats.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final (id, key) = cats[i];
          final active = selected == id;
          return FilterChip(
            selected: active,
            label: Text(AppStrings.t(context, key)),
            onSelected: (_) => onSelect(id),
            selectedColor: AppColors.primary.withValues(alpha: 0.2),
            checkmarkColor: AppColors.primary,
          );
        },
      ),
    );
  }
}

class _RecipeCard extends StatelessWidget {
  final Recipe recipe;
  final bool showNutrition;

  const _RecipeCard({required this.recipe, required this.showNutrition});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => RecipeDetailScreen(recipeId: recipe.id)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(child: Text(recipe.emoji, style: const TextStyle(fontSize: 26))),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(recipe.localizedName(AppStrings.languageCodeOf(context)), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                      const SizedBox(height: 4),
                      Text(
                        '${AppStrings.categoryLabel(context, recipe.category)} · ${AppStrings.t(context, 'totalTime', {'min': recipe.totalMinutes.toString()})}',
                        style: const TextStyle(color: AppColors.onSurfaceVariant, fontSize: 12),
                      ),
                      if (showNutrition)
                        Text(
                          AppStrings.t(context, 'calories', {'kcal': recipe.calories.toString()}),
                          style: const TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.w600),
                        ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppColors.onSurfaceVariant),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
