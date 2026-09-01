/// Rule definitions for the Funded Traders module.
///
/// The whole module is data-driven: a prop-firm challenge is just a list of
/// [FundedRule]s + some metadata. Adding a new rule with an existing
/// [evaluatorKey] is pure config (a new threshold). Only a brand-new *kind*
/// of check requires touching the engine (a new evaluator branch).
library;

/// What happens when a rule is violated.
enum RuleType {
  /// Fatal — violating it fails the account (daily/overall loss limits).
  breach,

  /// Affects payout eligibility, not survival (e.g. 20% consistency rule).
  consistency,

  /// Discipline guard — surfaces a warning/note, never fails the account
  /// (e.g. min trade duration, max risk per trade sizing).
  behavioral,
}

/// The window a rule is evaluated over.
enum RuleScope {
  /// Checked on a single trade (duration, per-trade risk).
  perTrade,

  /// Checked on a day's aggregate P/L (daily loss limit).
  perDay,

  /// Checked on the whole account/payout cycle (max drawdown, consistency).
  cumulative,
}

/// Live status of a rule for a given account state.
enum RuleStatus {
  /// Within limits.
  pass,

  /// Getting close / soft violation (behavioral).
  warning,

  /// Hard breach — account failed for this rule.
  breached,

  /// Not applicable yet (e.g. consistency before any profit).
  info,
}

extension RuleTypeLabel on RuleType {
  String get label {
    switch (this) {
      case RuleType.breach:
        return 'Batas Fatal';
      case RuleType.consistency:
        return 'Konsistensi';
      case RuleType.behavioral:
        return 'Disiplin';
    }
  }
}

extension RuleScopeKey on RuleScope {
  String get key {
    switch (this) {
      case RuleScope.perTrade:
        return 'perTrade';
      case RuleScope.perDay:
        return 'perDay';
      case RuleScope.cumulative:
        return 'cumulative';
    }
  }

  static RuleScope fromKey(String? k) {
    switch (k) {
      case 'perTrade':
        return RuleScope.perTrade;
      case 'perDay':
        return RuleScope.perDay;
      default:
        return RuleScope.cumulative;
    }
  }
}

extension RuleTypeKey on RuleType {
  String get key {
    switch (this) {
      case RuleType.breach:
        return 'breach';
      case RuleType.consistency:
        return 'consistency';
      case RuleType.behavioral:
        return 'behavioral';
    }
  }

  static RuleType fromKey(String? k) {
    switch (k) {
      case 'breach':
        return RuleType.breach;
      case 'consistency':
        return RuleType.consistency;
      default:
        return RuleType.behavioral;
    }
  }
}

/// A single rule of a prop-firm challenge. Serializable so it can be snapshot
/// into a [FundedAccount] at creation time (historical accounts keep their
/// original rules even if the catalog later changes).
class FundedRule {
  final String id;
  final String label;
  final String description;
  final RuleType type;
  final RuleScope scope;

  /// Which engine evaluator computes this rule. Rules that share an evaluator
  /// differ only by [threshold] — that is the data-driven boundary.
  final String evaluatorKey;

  /// The numeric limit. Meaning depends on [unit]:
  /// usd → money limit (may be negative for a loss floor); sec → seconds;
  /// pct → fraction 0..1; count → integer count.
  final double? threshold;

  /// 'usd' | 'sec' | 'pct' | 'count'
  final String unit;

  const FundedRule({
    required this.id,
    required this.label,
    required this.description,
    required this.type,
    required this.scope,
    required this.evaluatorKey,
    required this.threshold,
    required this.unit,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'description': description,
        'type': type.key,
        'scope': scope.key,
        'evaluatorKey': evaluatorKey,
        'threshold': threshold,
        'unit': unit,
      };

  factory FundedRule.fromJson(Map<String, dynamic> j) => FundedRule(
        id: j['id'].toString(),
        label: j['label']?.toString() ?? '',
        description: j['description']?.toString() ?? '',
        type: RuleTypeKey.fromKey(j['type']?.toString()),
        scope: RuleScopeKey.fromKey(j['scope']?.toString()),
        evaluatorKey: j['evaluatorKey']?.toString() ?? '',
        threshold: (j['threshold'] as num?)?.toDouble(),
        unit: j['unit']?.toString() ?? 'usd',
      );
}

/// Result of evaluating one [FundedRule] against the current account state.
class RuleEvaluation {
  final FundedRule rule;
  final RuleStatus status;

  /// Human-readable summary, e.g. "Rugi hari ini -$120 dari batas -$250".
  final String detail;

  /// Current measured value (money/seconds/fraction/count) — for meters.
  final double? currentValue;

  /// The limit it is measured against.
  final double? limitValue;

  /// 0..1 how much of the "budget" toward a breach is used (for progress bars).
  final double? progress;

  const RuleEvaluation({
    required this.rule,
    required this.status,
    required this.detail,
    this.currentValue,
    this.limitValue,
    this.progress,
  });
}
