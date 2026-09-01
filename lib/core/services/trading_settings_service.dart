import 'package:shared_preferences/shared_preferences.dart';

class TradingSettings {
  final double dailyTarget; // in account currency (Rp)
  final double maxDailyLoss; // in account currency (Rp)

  const TradingSettings({
    required this.dailyTarget,
    required this.maxDailyLoss,
  });

  static const defaults = TradingSettings(
    dailyTarget: 500000,
    maxDailyLoss: 500000,
  );
}

class TradingSettingsService {
  TradingSettingsService._();
  static final TradingSettingsService instance = TradingSettingsService._();

  static const _targetKey = 'trading_daily_target';
  static const _maxLossKey = 'trading_max_daily_loss';

  Future<TradingSettings> get() async {
    final prefs = await SharedPreferences.getInstance();
    return TradingSettings(
      dailyTarget:
          prefs.getDouble(_targetKey) ?? TradingSettings.defaults.dailyTarget,
      maxDailyLoss:
          prefs.getDouble(_maxLossKey) ?? TradingSettings.defaults.maxDailyLoss,
    );
  }

  Future<void> save(TradingSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_targetKey, settings.dailyTarget);
    await prefs.setDouble(_maxLossKey, settings.maxDailyLoss);
  }
}
