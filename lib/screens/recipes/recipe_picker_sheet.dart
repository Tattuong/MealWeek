import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_strings.dart';
import '../../models/recipe.dart';
import '../../providers/meal_provider.dart';
import 'recipe_detail_screen.dart';

class RecipePickerSheet {
  static Future<String?> show(BuildContext context, {MealSlot? slot, String? category}) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => _RecipePickerBody(slot: slot, category: category),
    );
  }
}

class _RecipePickerBody extends StatefulWidget {
  final MealSlot? slot;
  final String? category;

  const _RecipePickerBody({this.slot, this.category});

  @override
  State<_RecipePickerBody> createState() => _RecipePickerBodyState();
}

class _RecipePickerBodyState extends State<_RecipePickerBody> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final meal = context.watch<MealProvider>();
    var list = meal.searchRecipes(_query, languageCode: AppStrings.languageCodeOf(context));
    if (widget.category != null) {
      list = list.where((r) => r.category == widget.category).toList();
    } else if (widget.slot != null) {
      final cat = switch (widget.slot!) {
        MealSlot.breakfast => 'breakfast',
        MealSlot.lunch => 'lunch',
        MealSlot.dinner => 'dinner',
        MealSlot.snack => 'snack',
      };
      list = list.where((r) => r.category == cat).toList();
    }

    final height = MediaQuery.sizeOf(context).height * 0.75;

    return SafeArea(
      child: SizedBox(
        height: height,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                decoration: InputDecoration(hintText: AppStrings.t(context, 'searchRecipes'), prefixIcon: const Icon(Icons.search)),
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: list.length,
                itemBuilder: (_, i) {
                  final r = list[i];
                  return ListTile(
                    leading: Text(r.emoji, style: const TextStyle(fontSize: 24)),
                    title: Text(r.localizedName(AppStrings.languageCodeOf(context)), style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(AppStrings.categoryLabel(context, r.category)),
                    onTap: () => Navigator.pop(context, r.id),
                    trailing: IconButton(
                      icon: const Icon(Icons.info_outline),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => RecipeDetailScreen(recipeId: r.id)),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
