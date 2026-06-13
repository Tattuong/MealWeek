class IapConstants {
  IapConstants._();

  static const String appCode = 'R211';
  static const String productPrefix = 'mw';

  static const String remoteConfigUrl = 'https://api2.blwsmartware.net/R211.json';

  static const Duration configTimeout = Duration(seconds: 10);

  static const List<String> coinPackIds = [
    'mw_pack_1',
    'mw_pack_2',
    'mw_pack_3',
    'mw_pack_4',
    'mw_pack_5',
    'mw_pack_6',
    'mw_pack_7',
    'mw_pack_8',
    'mw_pack_9',
    'mw_pack_10',
  ];

  static const List<int> coinPackAmounts = [
    50,
    100,
    200,
    350,
    500,
    750,
    1000,
    1500,
    2200,
    3000,
  ];

  static int coinsForProduct(String productId) {
    final index = coinPackIds.indexOf(productId);
    if (index < 0) return 0;
    return coinPackAmounts[index];
  }

  static const int freePlanLimit = 30;
  static const int dailyLoginReward = 10;
  static const int planReward = 8;
  static const int maxPlanRewardsPerDay = 3;
}
