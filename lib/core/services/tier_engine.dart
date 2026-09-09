import '../models/tier_plan.dart';

/// Computed state for the Scalping Guard, derived purely from a [ScalingPlan],
/// the current Vault balance, and today's realized PnL. No I/O, no side effects
/// — the single source of truth the dashboard UI and the auto-lock trigger read.
class ScalingStatus {
  final double balance;
  final double dailyPnl;

  final TierPlan? activeTier;
  final TierPlan? nextTier;

  /// Balance still needed to reach [nextTier] (0 if none / already there).
  final double amountToNextTier;

  /// Progress across the active tier's band toward the next tier (0..1).
  final double progressToNext;

  /// dailyPnl / dailyTarget, clamped 0..1.
  final double targetProgress;

  /// Share of the daily-loss budget already used (0..1).
  final double lossUsed;

  /// Money still allowed before hitting the daily target / the loss floor.
  final double remainingToTarget;
  final double remainingLossRoom;

  final bool targetReached;
  final bool lossLimitHit;

  const ScalingStatus({
    required this.balance,
    required this.dailyPnl,
    required this.activeTier,
    required this.nextTier,
    required this.amountToNextTier,
    required this.progressToNext,
    required this.targetProgress,
    required this.lossUsed,
    required this.remainingToTarget,
    required this.remainingLossRoom,
    required this.targetReached,
    required this.lossLimitHit,
  });

  /// The trigger for the Hard Overlay Lock: stop trading once today's target is
  /// booked OR the daily loss floor is hit. Read by the auto-lock wiring.
  bool get shouldLock => targetReached || lossLimitHit;

  /// Why the lock fired, for UI copy. Null when not locking.
  String? get lockReason {
    if (targetReached) return 'target';
    if (lossLimitHit) return 'loss';
    return null;
  }
}

/// Stateless evaluator over a [ScalingPlan].
class TierEngine {
  final ScalingPlan plan;
  const TierEngine(this.plan);

  /// The tier whose band contains [balance]. Balances below the lowest band
  /// clamp to the lowest tier; above the highest clamp to the top tier.
  TierPlan? activeTier(double balance) {
    final sorted = plan.sorted;
    if (sorted.isEmpty) return null;
    for (final t in sorted) {
      if (t.contains(balance)) return t;
    }
    return balance < sorted.first.minBalance ? sorted.first : sorted.last;
  }

  /// The tier immediately above the active one, or null at the top.
  TierPlan? nextTier(double balance) {
    final active = activeTier(balance);
    if (active == null) return null;
    final sorted = plan.sorted;
    final idx = sorted.indexWhere((t) => t.id == active.id);
    if (idx < 0 || idx + 1 >= sorted.length) return null;
    return sorted[idx + 1];
  }

  ScalingStatus evaluate({required double balance, double dailyPnl = 0}) {
    final active = activeTier(balance);
    final next = nextTier(balance);

    final target = active?.dailyTarget ?? 0;
    final maxLoss = active?.maxDailyLoss ?? 0;

    // Progress across the current band toward the next tier's floor.
    double progressToNext = 1;
    double amountToNext = 0;
    if (active != null && next != null) {
      final span = next.minBalance - active.minBalance;
      amountToNext = (next.minBalance - balance).clamp(0, double.infinity).toDouble();
      progressToNext = span <= 0
          ? 1
          : ((balance - active.minBalance) / span).clamp(0.0, 1.0).toDouble();
    }

    final loss = dailyPnl < 0 ? -dailyPnl : 0.0;
    final targetProgress =
        target <= 0 ? 0.0 : (dailyPnl / target).clamp(0.0, 1.0).toDouble();
    final lossUsed =
        maxLoss <= 0 ? 0.0 : (loss / maxLoss).clamp(0.0, 1.0).toDouble();

    return ScalingStatus(
      balance: balance,
      dailyPnl: dailyPnl,
      activeTier: active,
      nextTier: next,
      amountToNextTier: amountToNext,
      progressToNext: progressToNext,
      targetProgress: targetProgress,
      lossUsed: lossUsed,
      remainingToTarget: (target - dailyPnl).clamp(0, double.infinity).toDouble(),
      remainingLossRoom: (maxLoss - loss).clamp(0, double.infinity).toDouble(),
      targetReached: target > 0 && dailyPnl >= target,
      lossLimitHit: maxLoss > 0 && loss >= maxLoss,
    );
  }
}
