import 'package:flutter_test/flutter_test.dart';
import 'package:finvanso/core/models/tier_plan.dart';
import 'package:finvanso/core/services/tier_engine.dart';

void main() {
  final engine = TierEngine(ScalingPlan.seed());

  group('activeTier', () {
    test('picks the band the balance falls in', () {
      expect(engine.activeTier(5000000)?.id, 'phase-1');
      expect(engine.activeTier(15000000)?.id, 'phase-2');
      expect(engine.activeTier(30000000)?.id, 'phase-3');
      expect(engine.activeTier(80000000)?.id, 'phase-4');
    });

    test('clamps below lowest and above top (no ceiling)', () {
      expect(engine.activeTier(500000)?.id, 'phase-1'); // below Rp1jt
      expect(engine.activeTier(999999999)?.id, 'phase-4'); // way above
    });
  });

  group('nextTier & progress', () {
    test('reports the next band and amount needed', () {
      final s = engine.evaluate(balance: 5000000);
      expect(s.nextTier?.id, 'phase-2');
      expect(s.amountToNextTier, 5000000); // 10jt - 5jt
      expect(s.progressToNext, closeTo(0.44, 0.02)); // (5-1)/(10-1)
    });

    test('top tier has no next', () {
      final s = engine.evaluate(balance: 80000000);
      expect(s.nextTier, isNull);
      expect(s.progressToNext, 1);
    });
  });

  group('daily guard', () {
    test('target reached fires shouldLock (reason target)', () {
      // Phase 1 target = Rp1jt
      final s = engine.evaluate(balance: 5000000, dailyPnl: 1000000);
      expect(s.targetReached, isTrue);
      expect(s.lossLimitHit, isFalse);
      expect(s.shouldLock, isTrue);
      expect(s.lockReason, 'target');
      expect(s.remainingToTarget, 0);
    });

    test('loss floor hit fires shouldLock (reason loss)', () {
      // Phase 1 max loss = Rp300rb
      final s = engine.evaluate(balance: 5000000, dailyPnl: -300000);
      expect(s.lossLimitHit, isTrue);
      expect(s.shouldLock, isTrue);
      expect(s.lockReason, 'loss');
      expect(s.lossUsed, 1);
      expect(s.remainingLossRoom, 0);
    });

    test('inside the band, no lock, partial progress', () {
      final s = engine.evaluate(balance: 15000000, dailyPnl: 1000000);
      // Phase 2 target = Rp2jt → 50% progress
      expect(s.targetReached, isFalse);
      expect(s.shouldLock, isFalse);
      expect(s.targetProgress, closeTo(0.5, 0.001));
      expect(s.remainingToTarget, 1000000);
    });
  });

  test('lot multiplier scales per tier', () {
    expect(engine.activeTier(5000000)?.lotMultiplier, 1);
    expect(engine.activeTier(15000000)?.lotMultiplier, 2);
    expect(engine.activeTier(30000000)?.lotMultiplier, 5);
    expect(engine.activeTier(80000000)?.lotMultiplier, 10);
  });
}
