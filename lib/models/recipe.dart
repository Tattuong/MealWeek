enum MealSlot { breakfast, lunch, dinner, snack }

extension MealSlotExt on MealSlot {
  String get key => name;

  static MealSlot? fromKey(String? key) {
    if (key == null) return null;
    for (final slot in MealSlot.values) {
      if (slot.name == key) return slot;
    }
    return null;
  }
}

class Recipe {
  final String id;
  final String name;
  final String? nameEn;
  final String category;
  final String categoryVi;
  final String emoji;
  final int prepMinutes;
  final int cookMinutes;
  final int servings;
  final int calories;
  final List<String> ingredients;
  final List<String>? ingredientsEn;
  final List<String> steps;
  final List<String>? stepsEn;
  final List<String> tags;

  const Recipe({
    required this.id,
    required this.name,
    this.nameEn,
    required this.category,
    required this.categoryVi,
    required this.emoji,
    required this.prepMinutes,
    required this.cookMinutes,
    required this.servings,
    required this.calories,
    required this.ingredients,
    this.ingredientsEn,
    required this.steps,
    this.stepsEn,
    required this.tags,
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      id: json['id'] as String,
      name: json['name'] as String,
      nameEn: json['nameEn'] as String?,
      category: json['category'] as String,
      categoryVi: json['categoryVi'] as String? ?? json['category'] as String,
      emoji: json['emoji'] as String? ?? '🍽️',
      prepMinutes: (json['prepMinutes'] as num?)?.toInt() ?? 15,
      cookMinutes: (json['cookMinutes'] as num?)?.toInt() ?? 20,
      servings: (json['servings'] as num?)?.toInt() ?? 2,
      calories: (json['calories'] as num?)?.toInt() ?? 400,
      ingredients: (json['ingredients'] as List<dynamic>).map((e) => e.toString()).toList(),
      ingredientsEn: (json['ingredientsEn'] as List<dynamic>?)?.map((e) => e.toString()).toList(),
      steps: (json['steps'] as List<dynamic>).map((e) => e.toString()).toList(),
      stepsEn: (json['stepsEn'] as List<dynamic>?)?.map((e) => e.toString()).toList(),
      tags: (json['tags'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const [],
    );
  }

  int get totalMinutes => prepMinutes + cookMinutes;

  String localizedName(String languageCode) =>
      languageCode == 'vi' ? name : (nameEn ?? name);

  List<String> localizedIngredients(String languageCode) =>
      languageCode == 'vi' ? ingredients : (ingredientsEn ?? ingredients);

  List<String> localizedSteps(String languageCode) =>
      languageCode == 'vi' ? steps : (stepsEn ?? steps);
}

class DayPlan {
  final Map<MealSlot, String?> meals;

  const DayPlan({this.meals = const {}});

  DayPlan copyWith({Map<MealSlot, String?>? meals}) => DayPlan(meals: meals ?? this.meals);

  String? recipeIdFor(MealSlot slot) => meals[slot];

  Map<String, dynamic> toJson() => {
        for (final slot in MealSlot.values) slot.name: meals[slot],
      };

  factory DayPlan.fromJson(Map<String, dynamic> json) {
    final meals = <MealSlot, String?>{};
    for (final slot in MealSlot.values) {
      meals[slot] = json[slot.name] as String?;
    }
    return DayPlan(meals: meals);
  }
}

class WeeklyPlan {
  final DateTime weekStart;
  final List<DayPlan> days;

  const WeeklyPlan({required this.weekStart, required this.days});

  factory WeeklyPlan.empty(DateTime weekStart) {
    return WeeklyPlan(
      weekStart: normalizeWeekStart(weekStart),
      days: List.generate(7, (_) => const DayPlan()),
    );
  }

  static DateTime normalizeWeekStart(DateTime date) {
    final weekday = date.weekday;
    return DateTime(date.year, date.month, date.day).subtract(Duration(days: weekday - 1));
  }

  DateTime dateForDay(int dayIndex) => weekStart.add(Duration(days: dayIndex));

  DayPlan dayAt(int index) => days[index];

  WeeklyPlan updateDay(int index, DayPlan plan) {
    final updated = List<DayPlan>.from(days);
    updated[index] = plan;
    return WeeklyPlan(weekStart: weekStart, days: updated);
  }

  WeeklyPlan setMeal(int dayIndex, MealSlot slot, String? recipeId) {
    final day = days[dayIndex];
    final meals = Map<MealSlot, String?>.from(day.meals);
    meals[slot] = recipeId;
    return updateDay(dayIndex, DayPlan(meals: meals));
  }

  int get filledSlots {
    var count = 0;
    for (final day in days) {
      for (final id in day.meals.values) {
        if (id != null && id.isNotEmpty) count++;
      }
    }
    return count;
  }

  bool get isComplete => filledSlots >= 21;

  Map<String, dynamic> toJson() => {
        'weekStart': weekStart.toIso8601String(),
        'days': days.map((d) => d.toJson()).toList(),
      };

  factory WeeklyPlan.fromJson(Map<String, dynamic> json) {
    final start = DateTime.parse(json['weekStart'] as String);
    final rawDays = json['days'] as List<dynamic>? ?? [];
    final days = rawDays.map((d) => DayPlan.fromJson(Map<String, dynamic>.from(d as Map))).toList();
    while (days.length < 7) {
      days.add(const DayPlan());
    }
    return WeeklyPlan(weekStart: start, days: days.take(7).toList());
  }
}

class ShoppingItem {
  final String key;
  final String nameVi;
  final String nameEn;
  final int count;
  final bool checked;

  const ShoppingItem({
    required this.key,
    required this.nameVi,
    required this.nameEn,
    this.count = 1,
    this.checked = false,
  });

  String localizedName(String languageCode) =>
      languageCode == 'vi' ? nameVi : nameEn;

  ShoppingItem copyWith({String? nameEn, int? count, bool? checked}) {
    return ShoppingItem(
      key: key,
      nameVi: nameVi,
      nameEn: nameEn ?? this.nameEn,
      count: count ?? this.count,
      checked: checked ?? this.checked,
    );
  }

  Map<String, dynamic> toJson() => {
        'key': key,
        'nameVi': nameVi,
        'nameEn': nameEn,
        'count': count,
        'checked': checked,
      };

  factory ShoppingItem.fromJson(Map<String, dynamic> json) {
    final nameVi = json['nameVi'] as String? ?? json['name'] as String;
    final nameEn = json['nameEn'] as String? ?? nameVi;
    return ShoppingItem(
      key: json['key'] as String? ?? nameVi,
      nameVi: nameVi,
      nameEn: nameEn,
      count: (json['count'] as num?)?.toInt() ?? 1,
      checked: json['checked'] as bool? ?? false,
    );
  }
}

class CustomRecipe {
  final String id;
  final String name;
  final String category;
  final String emoji;
  final List<String> ingredients;
  final List<String> steps;

  const CustomRecipe({
    required this.id,
    required this.name,
    required this.category,
    this.emoji = '📝',
    this.ingredients = const [],
    this.steps = const [],
  });

  Recipe toRecipe() => Recipe(
        id: id,
        name: name,
        category: category,
        categoryVi: category,
        emoji: emoji,
        prepMinutes: 15,
        cookMinutes: 20,
        servings: 2,
        calories: 0,
        ingredients: ingredients,
        steps: steps,
        tags: const ['custom'],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category,
        'emoji': emoji,
        'ingredients': ingredients,
        'steps': steps,
      };

  factory CustomRecipe.fromJson(Map<String, dynamic> json) {
    return CustomRecipe(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String? ?? 'custom',
      emoji: json['emoji'] as String? ?? '📝',
      ingredients: (json['ingredients'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const [],
      steps: (json['steps'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const [],
    );
  }
}
