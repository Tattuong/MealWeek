import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../models/user_profile.dart';
import '../../providers/locale_provider.dart';
import '../../providers/meal_provider.dart';
import '../../providers/shop_provider.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/app_toast.dart';
import '../../widgets/coin_balance_chip.dart';
import '../privacy_policy_screen.dart';
import '../shop/shop_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _version = '';

  @override
  void initState() {
    super.initState();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    final info = await PackageInfo.fromPlatform();
    if (mounted) setState(() => _version = info.version);
  }

  Future<void> _editProfile(MealProvider meal) async {
    final nameCtrl = TextEditingController(text: meal.profile.name);
    var emoji = meal.profile.avatarEmoji;

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.viewInsetsOf(ctx).bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(AppStrings.t(context, 'editProfile'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 16),
              TextField(controller: nameCtrl, decoration: InputDecoration(labelText: AppStrings.t(context, 'yourName'))),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: ['🍽️', '👨‍🍳', '🥗', '🍜', '🥘'].map((e) {
                  final selected = emoji == e;
                  return GestureDetector(
                    onTap: () => setSheet(() => emoji = e),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: selected ? AppColors.primary.withValues(alpha: 0.15) : AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(12),
                        border: selected ? Border.all(color: AppColors.primary) : null,
                      ),
                      child: Text(e, style: const TextStyle(fontSize: 24)),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(AppStrings.t(context, 'save')),
              ),
            ],
          ),
        ),
      ),
    );

    if (saved == true) {
      await meal.updateProfile(UserProfile(name: nameCtrl.text.trim(), avatarEmoji: emoji));
      if (mounted) AppToast.show(context, title: AppStrings.t(context, 'save'));
    }
  }

  Future<void> _pickLanguage(LocaleProvider locale) async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Text('🇺🇸', style: TextStyle(fontSize: 22)),
              title: Text(AppStrings.t(context, 'languageEnglish')),
              trailing: !locale.isVietnamese ? const Icon(Icons.check_rounded, color: AppColors.primary) : null,
              onTap: () async {
                await locale.setEnglish();
                if (ctx.mounted) Navigator.pop(ctx);
              },
            ),
            ListTile(
              leading: const Text('🇻🇳', style: TextStyle(fontSize: 22)),
              title: Text(AppStrings.t(context, 'languageVietnamese')),
              trailing: locale.isVietnamese ? const Icon(Icons.check_rounded, color: AppColors.primary) : null,
              onTap: () async {
                await locale.setVietnamese();
                if (ctx.mounted) Navigator.pop(ctx);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _exportBackup(MealProvider meal, ShopProvider shop) async {
    if (!shop.hasExportBackup) {
      AppToast.show(context, title: AppStrings.t(context, 'exportBackupLocked'), icon: Icons.lock_outline);
      return;
    }
    final data = meal.exportData();
    await Clipboard.setData(ClipboardData(text: const JsonEncoder.withIndent('  ').convert(data)));
    if (mounted) AppToast.show(context, title: AppStrings.t(context, 'exportSuccess'));
  }

  @override
  Widget build(BuildContext context) {
    final meal = context.watch<MealProvider>();
    final shop = context.watch<ShopProvider>();
    final theme = context.watch<ThemeProvider>();
    final locale = context.watch<LocaleProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(AppStrings.t(context, 'settingsTitle'), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
              ),
              const CoinBalanceChip(),
            ],
          ),
          const SizedBox(height: 20),
          _SectionTitle(AppStrings.t(context, 'profile')),
          _SettingsTile(
            icon: Icons.person_outline,
            title: meal.profile.name.isNotEmpty ? meal.profile.name : AppStrings.t(context, 'yourName'),
            subtitle: '${meal.profile.avatarEmoji} · ${AppStrings.t(context, 'plansCount', {'count': meal.completedPlanCount.toString()})}',
            onTap: () => _editProfile(meal),
          ),
          const SizedBox(height: 16),
          _SectionTitle(AppStrings.t(context, 'appearance')),
          _SettingsTile(
            icon: isDark ? Icons.dark_mode : Icons.light_mode,
            title: isDark ? AppStrings.t(context, 'themeDark') : AppStrings.t(context, 'themeLight'),
            trailing: Switch(
              value: theme.isDarkMode,
              onChanged: (_) => theme.toggleTheme(),
            ),
          ),
          const SizedBox(height: 16),
          _SectionTitle(AppStrings.t(context, 'language')),
          _SettingsTile(
            icon: Icons.translate_rounded,
            title: locale.isVietnamese
                ? AppStrings.t(context, 'languageVietnamese')
                : AppStrings.t(context, 'languageEnglish'),
            subtitle: AppStrings.t(context, 'language'),
            onTap: () => _pickLanguage(locale),
          ),
          const SizedBox(height: 16),
          _SectionTitle(AppStrings.t(context, 'data')),
          _SettingsTile(
            icon: Icons.backup_outlined,
            title: AppStrings.t(context, 'exportBackup'),
            subtitle: shop.hasExportBackup ? null : AppStrings.t(context, 'exportBackupLocked'),
            onTap: () => _exportBackup(meal, shop),
          ),
          const SizedBox(height: 16),
          _SectionTitle(AppStrings.t(context, 'other')),
          _SettingsTile(
            icon: Icons.storefront_outlined,
            title: AppStrings.t(context, 'openShop'),
            subtitle: AppStrings.t(context, 'openShopDesc'),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ShopScreen())),
          ),
          _SettingsTile(
            icon: Icons.privacy_tip_outlined,
            title: AppStrings.t(context, 'privacyPolicy'),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen())),
          ),
          _SettingsTile(
            icon: Icons.info_outline,
            title: AppStrings.t(context, 'about'),
            subtitle: '${AppStrings.t(context, 'version')} $_version',
          ),
          const SizedBox(height: 24),
          Center(child: Text(AppStrings.t(context, 'copyright'), style: const TextStyle(color: AppColors.onSurfaceVariant, fontSize: 12))),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.onSurfaceVariant, fontSize: 13)),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Icon(icon, color: AppColors.primary, size: 22),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
                    if (subtitle != null)
                      Text(subtitle!, style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant)),
                  ],
                ),
              ),
              if (trailing != null)
                trailing!
              else if (onTap != null)
                const Icon(Icons.chevron_right, color: AppColors.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
