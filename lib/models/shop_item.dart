import 'package:flutter/material.dart';

enum ShopItemType {
  theme,
  background,
  feature,
  removeAds,
}

enum ShopItemCategory {
  themes,
  backgrounds,
  features,
  premium,
}

class ShopItem {
  final String id;
  final String nameKey;
  final String descKey;
  final int price;
  final ShopItemType type;
  final ShopItemCategory category;
  final IconData icon;
  final bool oneTime;

  const ShopItem({
    required this.id,
    required this.nameKey,
    required this.descKey,
    required this.price,
    required this.type,
    required this.category,
    required this.icon,
    this.oneTime = true,
  });
}

class ShopCatalog {
  ShopCatalog._();

  static const String defaultThemeId = 'theme_default';
  static const String defaultBackgroundId = 'bg_default';

  static const List<ShopItem> items = [
    ShopItem(
      id: 'remove_ads',
      nameKey: 'shopRemoveAds',
      descKey: 'shopRemoveAdsDesc',
      price: 500,
      type: ShopItemType.removeAds,
      category: ShopItemCategory.premium,
      icon: Icons.block_outlined,
    ),
    ShopItem(
      id: 'theme_fresh',
      nameKey: 'shopThemeFresh',
      descKey: 'shopThemeFreshDesc',
      price: 200,
      type: ShopItemType.theme,
      category: ShopItemCategory.themes,
      icon: Icons.eco_outlined,
    ),
    ShopItem(
      id: 'theme_harvest',
      nameKey: 'shopThemeHarvest',
      descKey: 'shopThemeHarvestDesc',
      price: 200,
      type: ShopItemType.theme,
      category: ShopItemCategory.themes,
      icon: Icons.grass_outlined,
    ),
    ShopItem(
      id: 'theme_berry',
      nameKey: 'shopThemeBerry',
      descKey: 'shopThemeBerryDesc',
      price: 250,
      type: ShopItemType.theme,
      category: ShopItemCategory.themes,
      icon: Icons.local_florist_outlined,
    ),
    ShopItem(
      id: 'theme_ocean',
      nameKey: 'shopThemeOcean',
      descKey: 'shopThemeOceanDesc',
      price: 250,
      type: ShopItemType.theme,
      category: ShopItemCategory.themes,
      icon: Icons.water_outlined,
    ),
    ShopItem(
      id: 'bg_kitchen',
      nameKey: 'shopBgKitchen',
      descKey: 'shopBgKitchenDesc',
      price: 150,
      type: ShopItemType.background,
      category: ShopItemCategory.backgrounds,
      icon: Icons.kitchen_outlined,
    ),
    ShopItem(
      id: 'bg_garden',
      nameKey: 'shopBgGarden',
      descKey: 'shopBgGardenDesc',
      price: 150,
      type: ShopItemType.background,
      category: ShopItemCategory.backgrounds,
      icon: Icons.yard_outlined,
    ),
    ShopItem(
      id: 'bg_sunset',
      nameKey: 'shopBgSunset',
      descKey: 'shopBgSunsetDesc',
      price: 200,
      type: ShopItemType.background,
      category: ShopItemCategory.backgrounds,
      icon: Icons.wb_twilight_outlined,
    ),
    ShopItem(
      id: 'feat_unlimited_plans',
      nameKey: 'shopFeatUnlimited',
      descKey: 'shopFeatUnlimitedDesc',
      price: 300,
      type: ShopItemType.feature,
      category: ShopItemCategory.features,
      icon: Icons.all_inclusive,
    ),
    ShopItem(
      id: 'feat_nutrition_info',
      nameKey: 'shopFeatNutrition',
      descKey: 'shopFeatNutritionDesc',
      price: 200,
      type: ShopItemType.feature,
      category: ShopItemCategory.features,
      icon: Icons.monitor_heart_outlined,
    ),
    ShopItem(
      id: 'feat_smart_suggest',
      nameKey: 'shopFeatSmartSuggest',
      descKey: 'shopFeatSmartSuggestDesc',
      price: 250,
      type: ShopItemType.feature,
      category: ShopItemCategory.features,
      icon: Icons.auto_awesome_outlined,
    ),
    ShopItem(
      id: 'feat_custom_recipes',
      nameKey: 'shopFeatCustomRecipes',
      descKey: 'shopFeatCustomRecipesDesc',
      price: 200,
      type: ShopItemType.feature,
      category: ShopItemCategory.features,
      icon: Icons.edit_note_outlined,
    ),
    ShopItem(
      id: 'feat_export_backup',
      nameKey: 'shopFeatExport',
      descKey: 'shopFeatExportDesc',
      price: 200,
      type: ShopItemType.feature,
      category: ShopItemCategory.features,
      icon: Icons.backup_outlined,
    ),
    ShopItem(
      id: 'feat_shopping_share',
      nameKey: 'shopFeatShoppingShare',
      descKey: 'shopFeatShoppingShareDesc',
      price: 150,
      type: ShopItemType.feature,
      category: ShopItemCategory.features,
      icon: Icons.share_outlined,
    ),
  ];

  static ShopItem? find(String id) {
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  }
}
