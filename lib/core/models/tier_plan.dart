/// Data-driven tier for the Scalping Guard compounding engine.
///
/// A [TierPlan] maps a Vault balance band to a daily target, a max daily loss,
/// and a lot-size multiplier. The set of tiers is stored as editable data (not
/// hardcoded), so the plan can evolve — add a phase, change a number — without
/// touching the engine. See [ScalingPlan] for the ordered collection.
class TierPlan {
  final String id;
  final String label; // e.g. "Phase 1"

  /// Inclusive lower bound of the balance band.
  final double minBalance;

  /// Inclusive upper bound; `null` means "no ceiling" (the top tier).
  final double? maxBalance;

  final double dailyTarget;
  final double maxDailyLoss;
  final double lotMultiplier;

  /// Display / evaluation order (ascending by balance).
  final int order;

  const TierPlan({
    required this.id,
    required this.label,
    required this.minBalance,
    required this.maxBalance,
    required this.dailyTarget,
    required this.maxDailyLoss,
    required this.lotMultiplier,
    required this.order,
  });

  /// True when [balance] falls inside this tier's band.
  bool contains(double balance) {
    if (balance < minBalance) return false;
    if (maxBalance == null) return true;
    return balance <= maxBalance!;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'minBalance': minBalance,
        'maxBalance': maxBalance,
        'dailyTarget': dailyTarget,
        'maxDailyLoss': maxDailyLoss,
        'lotMultiplier': lotMultiplier,
        'order': order,
      };

  factory TierPlan.fromJson(Map<String, dynamic> j) => TierPlan(
        id: j['id']?.toString() ?? DateTime.now().microsecondsSinceEpoch.toString(),
        label: j['label']?.toString() ?? 'Tier',
        minBalance: (j['minBalance'] as num?)?.toDouble() ?? 0,
        maxBalance: (j['maxBalance'] as num?)?.toDouble(),
        dailyTarget: (j['dailyTarget'] as num?)?.toDouble() ?? 0,
        maxDailyLoss: (j['maxDailyLoss'] as num?)?.toDouble() ?? 0,
        lotMultiplier: (j['lotMultiplier'] as num?)?.toDouble() ?? 1,
        order: (j['order'] as num?)?.toInt() ?? 0,
      );

  TierPlan copyWith({
    String? label,
    double? minBalance,
    double? maxBalance,
    bool clearMaxBalance = false,
    double? dailyTarget,
    double? maxDailyLoss,
    double? lotMultiplier,
    int? order,
  }) =>
      TierPlan(
        id: id,
        label: label ?? this.label,
        minBalance: minBalance ?? this.minBalance,
        maxBalance: clearMaxBalance ? null : (maxBalance ?? this.maxBalance),
        dailyTarget: dailyTarget ?? this.dailyTarget,
        maxDailyLoss: maxDailyLoss ?? this.maxDailyLoss,
        lotMultiplier: lotMultiplier ?? this.lotMultiplier,
        order: order ?? this.order,
      );
}

/// An ordered, editable collection of [TierPlan]s plus the currency they are
/// expressed in. This is the "dynamic planning" the user configures.
class ScalingPlan {
  final List<TierPlan> tiers;
  final String currency; // ISO-ish code used for formatting, e.g. "IDR"

  const ScalingPlan({required this.tiers, this.currency = 'IDR'});

  /// Tiers sorted by their [TierPlan.order] then [TierPlan.minBalance].
  List<TierPlan> get sorted {
    final list = [...tiers];
    list.sort((a, b) {
      final byOrder = a.order.compareTo(b.order);
      return byOrder != 0 ? byOrder : a.minBalance.compareTo(b.minBalance);
    });
    return list;
  }

  Map<String, dynamic> toJson() => {
        'currency': currency,
        'tiers': tiers.map((t) => t.toJson()).toList(),
      };

  factory ScalingPlan.fromJson(Map<String, dynamic> j) => ScalingPlan(
        currency: j['currency']?.toString() ?? 'IDR',
        tiers: ((j['tiers'] as List?) ?? const [])
            .whereType<Map>()
            .map((m) => TierPlan.fromJson(m.cast<String, dynamic>()))
            .toList(),
      );

  ScalingPlan copyWith({List<TierPlan>? tiers, String? currency}) =>
      ScalingPlan(tiers: tiers ?? this.tiers, currency: currency ?? this.currency);

  /// The seed plan from the user's framework (Rp1jt → Rp100jt). Stored as data
  /// on first run so it can be edited freely afterwards.
  factory ScalingPlan.seed() => const ScalingPlan(
        currency: 'IDR',
        tiers: [
          TierPlan(
            id: 'phase-1',
            label: 'Phase 1',
            minBalance: 1000000,
            maxBalance: 9999999,
            dailyTarget: 1000000,
            maxDailyLoss: 300000,
            lotMultiplier: 1,
            order: 0,
          ),
          TierPlan(
            id: 'phase-2',
            label: 'Phase 2',
            minBalance: 10000000,
            maxBalance: 19999999,
            dailyTarget: 2000000,
            maxDailyLoss: 600000,
            lotMultiplier: 2,
            order: 1,
          ),
          TierPlan(
            id: 'phase-3',
            label: 'Phase 3',
            minBalance: 20000000,
            maxBalance: 49999999,
            dailyTarget: 5000000,
            maxDailyLoss: 1500000,
            lotMultiplier: 5,
            order: 2,
          ),
          TierPlan(
            id: 'phase-4',
            label: 'Phase 4',
            minBalance: 50000000,
            maxBalance: null, // ≥ Rp50jt, no ceiling
            dailyTarget: 10000000,
            maxDailyLoss: 3000000,
            lotMultiplier: 10,
            order: 3,
          ),
        ],
      );
}
