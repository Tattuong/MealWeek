import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_strings.dart';
import '../providers/meal_provider.dart';
import '../providers/shop_provider.dart';
import '../screens/home/home_screen.dart';
import '../screens/recipes/recipes_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/shopping/shopping_screen.dart';
import '../screens/shop/shop_screen.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/coin_balance_chip.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    final meal = context.read<MealProvider>();
    final shop = context.read<ShopProvider>();
    meal.onPlanCompleted = shop.rewardForPlanComplete;
  }

  @override
  Widget build(BuildContext context) {
    final bg = Theme.of(context).scaffoldBackgroundColor;
    final pages = [
      const HomeScreen(),
      const RecipesScreen(embedded: true),
      const ShoppingScreen(embedded: true),
      const ShopScreen(embedded: true),
      const SettingsScreen(),
    ];

    return Scaffold(
      backgroundColor: bg,
      appBar: _index >= 1 && _index <= 3
          ? AppBar(
              title: Text(_titleForIndex(context, _index)),
              actions: const [
                Padding(
                  padding: EdgeInsets.only(right: 8),
                  child: CoinBalanceChip(),
                ),
              ],
            )
          : null,
      body: Material(
        color: bg,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 320),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, animation) {
            final offset = Tween<Offset>(begin: const Offset(0.04, 0), end: Offset.zero).animate(animation);
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(position: offset, child: child),
            );
          },
          child: KeyedSubtree(
            key: ValueKey(_index),
            child: pages[_index],
          ),
        ),
      ),
      bottomNavigationBar: BottomNav(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
      ),
    );
  }

  String _titleForIndex(BuildContext context, int index) {
    return switch (index) {
      1 => AppStrings.t(context, 'recipesTitle'),
      2 => AppStrings.t(context, 'shoppingTitle'),
      3 => AppStrings.t(context, 'shopTitle'),
      _ => AppStrings.t(context, 'appName'),
    };
  }
}
