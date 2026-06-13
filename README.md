# MealWeek 🍽️

Weekly meal planner — plan 7 days of meals, auto-build your grocery list, 200 offline recipes.

## Features

- **7-day meal plan** — Breakfast, lunch, dinner for the full week
- **200 offline recipes** — Bundled locally, no network required
- **Grocery list** — Auto-generated from your weekly plan
- **Coin shop** — Earn coins or buy via Google Play (`mw_pack_1`–`mw_pack_10`)
- **Themes & backgrounds** — Customize with coins
- **Premium** — Unlimited plans, nutrition info, smart suggest, custom recipes, export backup, remove ads

## Package ID

| Platform | ID |
|----------|-----|
| Android | `com.mealweek.mealweek` |

## Google Play Setup

1. Create app in Play Console with package `com.mealweek.mealweek`
2. Add 10 **consumable** products: `mw_pack_1` … `mw_pack_10`
3. Upload signed AAB: `flutter build appbundle --release`
4. Host privacy policy (`docs/privacy_policy.html`)
5. Configure remote IAP JSON at `https://api2.blwsmartware.net/R211.json` (sample: `docs/R211.json`)
   - `disable: 1` → hide Google Billing purchases; coin shop still works
6. Replace `assets/logo.png` with your app icon

## IAP packs (mw_pack)

| Product ID | Coins |
|------------|-------|
| mw_pack_1 | 50 |
| mw_pack_2 | 100 |
| mw_pack_3 | 200 |
| mw_pack_4 | 350 |
| mw_pack_5 | 500 |
| mw_pack_6 | 750 |
| mw_pack_7 | 1000 |
| mw_pack_8 | 1500 |
| mw_pack_9 | 2200 |
| mw_pack_10 | 3000 |

## Earn coins (free)

- Daily claim in Shop: +10
- Complete a week plan: +8 (max 3/day)

## Build

```bash
flutter pub get
flutter run
flutter build appbundle --release
```

## Signing

Configure `android/key.properties` with your release keystore before publishing.
