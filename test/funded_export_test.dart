import 'package:flutter_test/flutter_test.dart';

import 'package:finvanso/core/models/funded_account.dart';
import 'package:finvanso/core/models/funded_trade.dart';
import 'package:finvanso/core/models/prop_firm.dart';
import 'package:finvanso/core/services/funded_rules_engine.dart';
import 'package:finvanso/core/services/funded_xlsx_exporter.dart';

void main() {
  final ch = PropFirmCatalog.wmt510Zero(5000);
  final acc = FundedAccount(
    id: 'a1',
    nickname: 'WMT Real 1',
    challenge: ch,
    startingBalance: 5000,
    startDate: DateTime(2026, 8, 1),
  );
  final base = DateTime(2026, 8, 4, 19, 10, 0);
  final trades = [
    FundedTrade(
      id: 't1',
      accountId: 'a1',
      entryTime: base,
      closeTime: base.add(const Duration(seconds: 270)),
      symbol: 'XAUUSD',
      orderType: 'BUY',
      lotSize: 0.1,
      entryPrice: 2500,
      slPrice: 2497,
      tpPrice: 2503,
      netPl: 30,
    ),
    FundedTrade(
      id: 't2',
      accountId: 'a1',
      entryTime: base.add(const Duration(days: 1)),
      closeTime: base.add(const Duration(days: 1, seconds: 60)),
      symbol: 'XAUUSD',
      orderType: 'SELL',
      lotSize: 0.2,
      entryPrice: 2510,
      netPl: -120,
    ),
    FundedTrade(
      id: 't3',
      accountId: 'a1',
      entryTime: base.add(const Duration(days: 2)),
      closeTime: base.add(const Duration(days: 2, seconds: 400)),
      symbol: 'EURUSD',
      orderType: 'BUY',
      lotSize: 0.5,
      entryPrice: 1.1,
      netPl: 200,
    ),
  ];

  test('engine computes balance, stats and per-trade checks', () {
    final d = const FundedRulesEngine().evaluate(acc, trades);
    expect(d.currentBalance, 5000 + 30 - 120 + 200);
    expect(d.totalTrades, 3);
    expect(d.wins, 2);
    expect(d.losses, 1);

    // t2: duration 60s < 120s and |netPl| 120 > 100 => both violations.
    final t2 = d.tradeChecks.firstWhere((c) => c.trade.id == 't2');
    expect(t2.durationViolation, isTrue);
    expect(t2.riskViolation, isTrue);

    // Not failed: worst day -120 is above daily floor -250, no drawdown breach.
    expect(d.accountFailed, isFalse);
  });

  test('daily loss breach fails the account', () {
    final bust = [
      FundedTrade(
        id: 'b1',
        accountId: 'a1',
        entryTime: base,
        closeTime: base.add(const Duration(minutes: 5)),
        symbol: 'XAUUSD',
        orderType: 'SELL',
        lotSize: 1.0,
        entryPrice: 2500,
        netPl: -300, // beyond -250 daily floor
      ),
    ];
    final d = const FundedRulesEngine().evaluate(acc, bust);
    expect(d.accountFailed, isTrue);
    expect(d.failReason, isNotNull);
  });

  test('xlsx exporter builds a non-empty workbook (PK zip header)', () {
    final d = const FundedRulesEngine().evaluate(acc, trades);
    final bytes = FundedXlsxExporter.instance.buildBytes(d);
    expect(bytes.length, greaterThan(0));
    expect(bytes[0], 0x50); // 'P'
    expect(bytes[1], 0x4B); // 'K'
  });
}
