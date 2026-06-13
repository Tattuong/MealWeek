import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../providers/meal_provider.dart';
import '../../providers/shop_provider.dart';
import '../../widgets/app_toast.dart';

class ShoppingScreen extends StatelessWidget {
  final bool embedded;

  const ShoppingScreen({super.key, this.embedded = false});

  @override
  Widget build(BuildContext context) {
    final meal = context.watch<MealProvider>();
    final shop = context.watch<ShopProvider>();
    final lang = AppStrings.languageCodeOf(context);
    final list = meal.shoppingList;
    final unchecked = list.where((i) => !i.checked).length;

    final body = list.isEmpty
        ? Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('🛒', style: TextStyle(fontSize: 56)),
                  const SizedBox(height: 16),
                  Text(AppStrings.t(context, 'shoppingEmpty'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Text(
                    AppStrings.t(context, 'shoppingEmptySub'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          )
        : Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        AppStrings.t(context, 'shoppingItems', {'count': unchecked.toString()}),
                        style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.onSurfaceVariant),
                      ),
                    ),
                    if (list.any((i) => i.checked))
                      TextButton(
                        onPressed: () => meal.clearCheckedShopping(),
                        child: Text(AppStrings.t(context, 'clearChecked')),
                      ),
                    if (shop.hasShoppingShare)
                      IconButton(
                        onPressed: () => _shareList(context, meal),
                        icon: const Icon(Icons.share_outlined),
                        tooltip: AppStrings.t(context, 'shareShopping'),
                      )
                    else
                      IconButton(
                        onPressed: () => AppToast.show(context, title: AppStrings.t(context, 'shareShoppingLocked'), icon: Icons.lock_outline),
                        icon: const Icon(Icons.share_outlined),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                  itemCount: list.length,
                  itemBuilder: (_, i) {
                    final item = list[i];
                    return CheckboxListTile(
                      value: item.checked,
                      onChanged: (_) => meal.toggleShoppingItem(i),
                      title: Text(
                        item.localizedName(lang),
                        style: TextStyle(
                          decoration: item.checked ? TextDecoration.lineThrough : null,
                          color: item.checked ? AppColors.onSurfaceVariant : null,
                        ),
                      ),
                      subtitle: item.count > 1 ? Text('x${item.count}') : null,
                      activeColor: AppColors.primary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    );
                  },
                ),
              ),
            ],
          );

    if (embedded) return SafeArea(child: body);
    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.t(context, 'shoppingTitle'))),
      body: body,
    );
  }

  void _shareList(BuildContext context, MealProvider meal) {
    final lang = AppStrings.languageCodeOf(context);
    final text = meal.shoppingList
        .where((i) => !i.checked)
        .map((i) => i.count > 1 ? '${i.localizedName(lang)} x${i.count}' : i.localizedName(lang))
        .join('\n');
    if (text.isEmpty) {
      AppToast.show(context, title: AppStrings.t(context, 'exportEmpty'));
      return;
    }
    Clipboard.setData(ClipboardData(text: '${AppStrings.t(context, 'shareListHeader')}\n\n$text'));
    AppToast.show(context, title: AppStrings.t(context, 'shareSuccess'));
  }
}
