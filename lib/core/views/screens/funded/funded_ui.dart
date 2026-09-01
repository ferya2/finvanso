import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../models/funded_rule.dart';
import '../../../services/funded_rules_engine.dart';

/// Shared palette, formatters and small building blocks for the Funded
/// Traders module. Keeps the page files focused on layout.
class Fx {
  Fx._();

  static const accent = Color(0xFF6366F1);
  static const accent2 = Color(0xFF8B5CF6);
  static const teal = Color(0xFF0F766E);
  static const success = Color(0xFF10B981);
  static const danger = Color(0xFFEF4444);
  static const warning = Color(0xFFF59E0B);

  static Color card(bool isDark) =>
      isDark ? const Color(0xFF1A1A1A) : Colors.white;
  static Color subCard(bool isDark) =>
      isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF5F5F7);
  static Color text(bool isDark) =>
      isDark ? Colors.white : const Color(0xFF1A1A1A);
  static Color? subtext(bool isDark) =>
      isDark ? Colors.grey[400] : Colors.grey[600];
  static Color border(bool isDark) =>
      isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE5E7EB);

  static final _usd =
      NumberFormat.currency(locale: 'en_US', symbol: '\$', decimalDigits: 2);

  static String usd(double v) => _usd.format(v);

  /// Signed money, e.g. "+$120.00" / "-$80.00".
  static String usdSigned(double v) {
    final s = _usd.format(v.abs());
    if (v > 0) return '+$s';
    if (v < 0) return '-$s';
    return s;
  }

  static String pct(double fraction, {int digits = 1}) =>
      '${(fraction * 100).toStringAsFixed(digits)}%';

  static Color pnlColor(double v) =>
      v > 0 ? success : (v < 0 ? danger : Colors.grey);

  static Color statusColor(RuleStatus s) {
    switch (s) {
      case RuleStatus.pass:
        return success;
      case RuleStatus.warning:
        return warning;
      case RuleStatus.breached:
        return danger;
      case RuleStatus.info:
        return Colors.blueGrey;
    }
  }

  static IconData statusIcon(RuleStatus s) {
    switch (s) {
      case RuleStatus.pass:
        return Icons.check_circle_rounded;
      case RuleStatus.warning:
        return Icons.warning_amber_rounded;
      case RuleStatus.breached:
        return Icons.cancel_rounded;
      case RuleStatus.info:
        return Icons.info_outline_rounded;
    }
  }

  static Color accountAccent(FundedDashboard d) {
    if (d.accountFailed) return danger;
    return Color(d.account.challenge.accentColor);
  }
}

/// A soft-cornered card container matching the app style.
class FxCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  const FxCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final card = Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: Fx.card(isDark),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Fx.border(isDark)),
      ),
      child: child,
    );
    if (onTap == null) return card;
    return GestureDetector(onTap: onTap, child: card);
  }
}

/// Status pill used across the module.
class FxStatusChip extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;
  const FxStatusChip({
    super.key,
    required this.label,
    required this.color,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, color: color, size: 14),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Horizontal progress meter (used for daily loss / drawdown budgets).
class FxMeter extends StatelessWidget {
  final double value; // 0..1
  final Color color;
  const FxMeter({super.key, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: LinearProgressIndicator(
        value: value.clamp(0.0, 1.0),
        minHeight: 8,
        backgroundColor: Fx.subCard(isDark),
        valueColor: AlwaysStoppedAnimation(color),
      ),
    );
  }
}
