import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';

import '../core/constants/iap_constants.dart';
import '../core/services/storage_service.dart';
import '../models/recipe.dart';
import '../models/user_profile.dart';

class MealProvider extends ChangeNotifier {
  static const _planKey = 'mw_weekly_plan';
  static const _shoppingKey = 'mw_shopping_list';
  static const _customRecipesKey = 'mw_custom_recipes';
  static const _planCountKey = 'mw_plan_count';
  static const _profileKey = 'mw_profile';

  final _uuid = const Uuid();

  List<Recipe> _recipes = [];
  WeeklyPlan? _currentPlan;
  List<ShoppingItem> _shoppingList = [];
  List<CustomRecipe> _customRecipes = [];
  UserProfile _profile = UserProfile.empty();
  int _completedPlanCount = 0;
  bool _isLoading = true;

  VoidCallback? onPlanCompleted;

  List<Recipe> get recipes => _recipes;
  WeeklyPlan? get currentPlan => _currentPlan;
  List<ShoppingItem> get shoppingList => _shoppingList;
  List<CustomRecipe> get customRecipes => _customRecipes;
  UserProfile get profile => _profile;
  int get completedPlanCount => _completedPlanCount;
  bool get isLoading => _isLoading;

  List<Recipe> get allRecipes => [
        ..._recipes,
        ..._customRecipes.map((c) => c.toRecipe()),
      ];

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();

    await _loadRecipesAsset();
    await _loadPersisted();

    _ensureCurrentWeekPlan();
    if (_shoppingList.isNotEmpty && _currentPlan != null) {
      _rebuildShoppingListFromPlan();
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> _loadRecipesAsset() async {
    try {
      final raw = await rootBundle.loadString('assets/data/recipes.json');
      final list = jsonDecode(raw) as List<dynamic>;
      _recipes = list.map((e) => Recipe.fromJson(Map<String, dynamic>.from(e as Map))).toList();
    } catch (e) {
      debugPrint('Failed to load recipes: $e');
      _recipes = [];
    }
  }

  Future<void> _loadPersisted() async {
    _completedPlanCount = await StorageService.instance.getInt(_planCountKey) ?? 0;

    final profileJson = await StorageService.instance.getData(_profileKey);
    if (profileJson != null) {
      _profile = UserProfile.fromJson(profileJson);
    }

    final customRaw = await StorageService.instance.getString(_customRecipesKey);
    if (customRaw != null) {
      final decoded = jsonDecode(customRaw);
      if (decoded is List) {
        _customRecipes = decoded
            .map((e) => CustomRecipe.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      }
    }

    final planJson = await StorageService.instance.getData(_planKey);
    if (planJson != null) {
      _currentPlan = WeeklyPlan.fromJson(planJson);
    }

    final shopRaw = await StorageService.instance.getStringList(_shoppingKey);
    if (shopRaw != null) {
      _shoppingList = shopRaw
          .map((s) => ShoppingItem.fromJson(jsonDecode(s) as Map<String, dynamic>))
          .toList();
    }
  }

  void _ensureCurrentWeekPlan() {
    final now = DateTime.now();
    final weekStart = WeeklyPlan.normalizeWeekStart(now);
    if (_currentPlan == null || !_sameDay(_currentPlan!.weekStart, weekStart)) {
      _currentPlan = WeeklyPlan.empty(now);
      _savePlan();
    }
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  Recipe? findRecipe(String? id) {
    if (id == null || id.isEmpty) return null;
    for (final r in _recipes) {
      if (r.id == id) return r;
    }
    for (final c in _customRecipes) {
      if (c.id == id) return c.toRecipe();
    }
    return null;
  }

  List<Recipe> recipesByCategory(String category) =>
      allRecipes.where((r) => r.category == category).toList();

  List<Recipe> searchRecipes(String query, {String languageCode = 'vi'}) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return allRecipes;
    return allRecipes.where((r) {
      return r.localizedName(languageCode).toLowerCase().contains(q) ||
          r.categoryVi.toLowerCase().contains(q) ||
          r.localizedIngredients(languageCode).any((i) => i.toLowerCase().contains(q));
    }).toList();
  }

  Future<bool> canCreatePlan({required bool hasUnlimited}) async {
    if (hasUnlimited) return true;
    return _completedPlanCount < IapConstants.freePlanLimit;
  }

  Future<void> assignMeal(int dayIndex, MealSlot slot, String recipeId) async {
    if (_currentPlan == null) return;
    _currentPlan = _currentPlan!.setMeal(dayIndex, slot, recipeId);
    await _savePlan();
    notifyListeners();
  }

  Future<void> clearMeal(int dayIndex, MealSlot slot) async {
    if (_currentPlan == null) return;
    _currentPlan = _currentPlan!.setMeal(dayIndex, slot, null);
    await _savePlan();
    notifyListeners();
  }

  Future<void> autoFillWeek({required bool hasSmartSuggest}) async {
    if (_currentPlan == null) return;
    var plan = _currentPlan!;
    final slots = [MealSlot.breakfast, MealSlot.lunch, MealSlot.dinner];
    final byCat = {
      MealSlot.breakfast: recipesByCategory('breakfast'),
      MealSlot.lunch: recipesByCategory('lunch'),
      MealSlot.dinner: recipesByCategory('dinner'),
    };

    for (var d = 0; d < 7; d++) {
      for (final slot in slots) {
        if (plan.dayAt(d).recipeIdFor(slot) != null) continue;
        final pool = byCat[slot] ?? [];
        if (pool.isEmpty) continue;
        final index = hasSmartSuggest ? (d * 3 + slots.indexOf(slot)) % pool.length : d % pool.length;
        plan = plan.setMeal(d, slot, pool[index].id);
      }
    }
    _currentPlan = plan;
    await _savePlan();
    notifyListeners();
  }

  Future<bool> finalizeWeekPlan({String languageCode = 'vi'}) async {
    if (_currentPlan == null || _currentPlan!.filledSlots == 0) return false;
    _completedPlanCount++;
    await StorageService.instance.saveInt(_planCountKey, _completedPlanCount);
    generateShoppingList();
    onPlanCompleted?.call();
    notifyListeners();
    return true;
  }

  void generateShoppingList() {
    _rebuildShoppingListFromPlan();
  }

  void _rebuildShoppingListFromPlan() {
    if (_currentPlan == null) return;
    final checkedByKey = {for (final i in _shoppingList) i.key: i.checked};
    final counts = <String, ({int count, String nameEn})>{};

    for (final day in _currentPlan!.days) {
      for (final id in day.meals.values) {
        final recipe = findRecipe(id);
        if (recipe == null) continue;
        final viList = recipe.ingredients;
        final enList = recipe.localizedIngredients('en');
        for (var i = 0; i < viList.length; i++) {
          final key = viList[i].trim();
          if (key.isEmpty) continue;
          final en = i < enList.length ? enList[i].trim() : key;
          final existing = counts[key];
          counts[key] = (
            count: (existing?.count ?? 0) + 1,
            nameEn: existing?.nameEn ?? en,
          );
        }
      }
    }

    _shoppingList = counts.entries
        .map(
          (e) => ShoppingItem(
            key: e.key,
            nameVi: e.key,
            nameEn: e.value.nameEn,
            count: e.value.count,
            checked: checkedByKey[e.key] ?? false,
          ),
        )
        .toList()
      ..sort((a, b) => a.nameVi.compareTo(b.nameVi));
    _saveShoppingList();
    notifyListeners();
  }

  Future<void> toggleShoppingItem(int index) async {
    if (index < 0 || index >= _shoppingList.length) return;
    final item = _shoppingList[index];
    _shoppingList[index] = item.copyWith(checked: !item.checked);
    await _saveShoppingList();
    notifyListeners();
  }

  Future<void> clearCheckedShopping() async {
    _shoppingList = _shoppingList.where((i) => !i.checked).toList();
    await _saveShoppingList();
    notifyListeners();
  }

  Future<bool> addCustomRecipe({
    required String name,
    required String category,
    required List<String> ingredients,
    required List<String> steps,
    required bool allowed,
  }) async {
    if (!allowed) return false;
    final recipe = CustomRecipe(
      id: 'custom_${_uuid.v4()}',
      name: name,
      category: category,
      ingredients: ingredients,
      steps: steps,
    );
    _customRecipes.add(recipe);
    await _saveCustomRecipes();
    notifyListeners();
    return true;
  }

  Future<void> updateProfile(UserProfile profile) async {
    _profile = profile;
    await StorageService.instance.saveData(_profileKey, profile.toJson());
    notifyListeners();
  }

  Map<String, dynamic> exportData() => {
        'profile': _profile.toJson(),
        'weeklyPlan': _currentPlan?.toJson(),
        'shoppingList': _shoppingList.map((e) => e.toJson()).toList(),
        'customRecipes': _customRecipes.map((e) => e.toJson()).toList(),
        'completedPlanCount': _completedPlanCount,
        'recipesCount': _recipes.length,
      };

  Future<void> _savePlan() async {
    if (_currentPlan == null) return;
    await StorageService.instance.saveData(_planKey, _currentPlan!.toJson());
  }

  Future<void> _saveShoppingList() async {
    final encoded = _shoppingList.map((e) => jsonEncode(e.toJson())).toList();
    await StorageService.instance.saveStringList(_shoppingKey, encoded);
  }

  Future<void> _saveCustomRecipes() async {
    await StorageService.instance.saveString(
      _customRecipesKey,
      jsonEncode(_customRecipes.map((e) => e.toJson()).toList()),
    );
  }
}
