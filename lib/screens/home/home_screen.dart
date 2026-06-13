import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/iap_constants.dart';
import '../../models/user_profile.dart';
import '../../models/recipe.dart';
import '../../providers/meal_provider.dart';
import '../../providers/shop_provider.dart';
import '../../widgets/shop_banner_ad.dart';
import '../recipes/recipe_detail_screen.dart';
import '../recipes/recipe_picker_sheet.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const _dayKeys = ['dayMon', 'dayTue', 'dayWed', 'dayThu', 'dayFri', 'daySat', 'daySun'];
  static const _slots = [MealSlot.breakfast, MealSlot.lunch, MealSlot.dinner];

  @override
  Widget build(BuildContext context) {
    final meal = context.watch<MealProvider>();
    final shop = context.watch<ShopProvider>();
    final plan = meal.currentPlan;
    final bg = shop.activeBackground;

    if (meal.isLoading || plan == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final weekLabel = DateFormat('dd/MM').format(plan.weekStart);

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Header(profile: meal.profile),
                  const SizedBox(height: 16),
                  _HeroCard(
                    gradient: bg.gradient,
                    title: AppStrings.t(context, 'weeklyPlan'),
                    subtitle: AppStrings.t(context, 'weekOf', {'date': weekLabel}),
                    progress: AppStrings.t(context, 'planProgress', {'filled': plan.filledSlots.toString()}),
                    recipeCount: AppStrings.t(context, 'recipeCount', {'count': meal.recipes.length.toString()}),
                  ),
                  const SizedBox(height: 12),
                  if (!shop.hasRemoveAds) const ShopBannerAd(),
                  const SizedBox(height: 12),
                  _ActionRow(plan: plan, shop: shop),
                  if (!shop.hasUnlimitedPlans)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        AppStrings.t(context, 'plansUsed', {
                          'count': meal.completedPlanCount.toString(),
                          'limit': IapConstants.freePlanLimit.toString(),
                        }),
                        style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant),
                      ),
                    ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (_, dayIndex) {
                  final day = plan.dayAt(dayIndex);
                  final date = plan.dateForDay(dayIndex);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _DayCard(
                      dayLabel: AppStrings.t(context, _dayKeys[dayIndex]),
                      dateLabel: DateFormat('dd/MM').format(date),
                      dayIndex: dayIndex,
                      day: day,
                      meal: meal,
                      shop: shop,
                    ),
                  );
                },
                childCount: 7,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final UserProfile profile;

  const _Header({required this.profile});

  @override
  Widget build(BuildContext context) {
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? AppStrings.t(context, 'greetingMorning')
        : hour < 18
            ? AppStrings.t(context, 'greetingAfternoon')
            : AppStrings.t(context, 'greetingEvening');
    final name = profile.name.isNotEmpty ? profile.name : AppStrings.t(context, 'defaultUserName');

    return Row(
      children: [
        Text(profile.avatarEmoji, style: const TextStyle(fontSize: 32)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(greeting, style: const TextStyle(color: AppColors.onSurfaceVariant, fontSize: 13)),
              Text('$name 👋', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
            ],
          ),
        ),
      ],
    );
  }
}

class _HeroCard extends StatelessWidget {
  final LinearGradient gradient;
  final String title;
  final String subtitle;
  final String progress;
  final String recipeCount;

  const _HeroCard({
    required this.gradient,
    required this.title,
    required this.subtitle,
    required this.progress,
    required this.recipeCount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: AppColors.primary.withValues(alpha: 0.25), blurRadius: 20, offset: const Offset(0, 8)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('🍽️', style: TextStyle(fontSize: 28)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
                    Text(subtitle, style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 13)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _Badge(text: progress),
              const SizedBox(width: 8),
              _Badge(text: recipeCount),
              const SizedBox(width: 8),
              _Badge(text: AppStrings.t(context, 'offlineBadge')),
            ],
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String text;

  const _Badge({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
    );
  }
}

class _ActionRow extends StatelessWidget {
  final WeeklyPlan plan;
  final ShopProvider shop;

  const _ActionRow({required this.plan, required this.shop});

  @override
  Widget build(BuildContext context) {
    final meal = context.read<MealProvider>();

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ActionChip(
          avatar: const Icon(Icons.auto_fix_high, size: 18, color: AppColors.primary),
          label: Text(AppStrings.t(context, 'autoFillWeek')),
          onPressed: () => meal.autoFillWeek(hasSmartSuggest: shop.hasSmartSuggest),
        ),
        ActionChip(
          avatar: const Icon(Icons.shopping_basket_outlined, size: 18, color: AppColors.primary),
          label: Text(AppStrings.t(context, 'generateShopping')),
          onPressed: () {
            meal.generateShoppingList();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(AppStrings.t(context, 'generateShopping'))),
            );
          },
        ),
        FilledButton.icon(
          onPressed: plan.filledSlots > 0
              ? () async {
                  final ok = await meal.finalizeWeekPlan();
                  if (context.mounted && ok) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(AppStrings.t(context, 'planComplete'))),
                    );
                  }
                }
              : null,
          icon: const Icon(Icons.check_circle_outline, size: 18),
          label: Text(AppStrings.t(context, 'finalizePlan')),
        ),
      ],
    );
  }
}

class _DayCard extends StatelessWidget {
  final String dayLabel;
  final String dateLabel;
  final int dayIndex;
  final DayPlan day;
  final MealProvider meal;
  final ShopProvider shop;

  const _DayCard({
    required this.dayLabel,
    required this.dateLabel,
    required this.dayIndex,
    required this.day,
    required this.meal,
    required this.shop,
  });

  String _slotLabel(BuildContext context, MealSlot slot) {
    return switch (slot) {
      MealSlot.breakfast => AppStrings.t(context, 'breakfast'),
      MealSlot.lunch => AppStrings.t(context, 'lunch'),
      MealSlot.dinner => AppStrings.t(context, 'dinner'),
      MealSlot.snack => AppStrings.t(context, 'snack'),
    };
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(dayLabel, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                const SizedBox(width: 8),
                Text(dateLabel, style: const TextStyle(color: AppColors.onSurfaceVariant, fontSize: 13)),
              ],
            ),
            const SizedBox(height: 12),
            for (final slot in HomeScreen._slots) ...[
              _MealSlotRow(
                label: _slotLabel(context, slot),
                recipe: meal.findRecipe(day.recipeIdFor(slot)),
                onTap: () => _pickRecipe(context, slot),
                onClear: day.recipeIdFor(slot) != null ? () => meal.clearMeal(dayIndex, slot) : null,
              ),
              if (slot != MealSlot.dinner) const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _pickRecipe(BuildContext context, MealSlot slot) async {
    final recipeId = await RecipePickerSheet.show(context, slot: slot);
    if (recipeId != null) {
      await meal.assignMeal(dayIndex, slot, recipeId);
    }
  }
}

class _MealSlotRow extends StatelessWidget {
  final String label;
  final Recipe? recipe;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  const _MealSlotRow({
    required this.label,
    required this.recipe,
    required this.onTap,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceVariant.withValues(alpha: 0.5),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: recipe != null
            ? () => Navigator.push(context, MaterialPageRoute(builder: (_) => RecipeDetailScreen(recipeId: recipe!.id)))
            : onTap,
        onLongPress: onClear,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              SizedBox(
                width: 52,
                child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: AppColors.onSurfaceVariant)),
              ),
              if (recipe != null) ...[
                Text(recipe!.emoji, style: const TextStyle(fontSize: 22)),
                const SizedBox(width: 8),
                Expanded(child: Text(recipe!.localizedName(AppStrings.languageCodeOf(context)), style: const TextStyle(fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis)),
                if (onClear != null)
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 18),
                    onPressed: onClear,
                    visualDensity: VisualDensity.compact,
                  ),
              ] else ...[
                const Icon(Icons.add_circle_outline, color: AppColors.primary, size: 20),
                const SizedBox(width: 8),
                Expanded(child: Text(AppStrings.t(context, 'emptySlot'), style: const TextStyle(color: AppColors.onSurfaceVariant, fontSize: 13))),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
