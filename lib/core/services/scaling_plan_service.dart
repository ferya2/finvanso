import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/tier_plan.dart';
import 'tier_engine.dart';

/// Persistence + state for the Scalping Guard tier engine.
///
/// The editable plan, the Vault balance and today's PnL are settings-like and
/// device-specific, so they live in SharedPreferences (same choice as the
/// other Quick Block / app settings). Records that must be backed up (a PnL
/// history ledger) will move to the SQLite doc-store in a later phase.
class ScalingPlanService {
  ScalingPlanService._();
  static final ScalingPlanService instance = ScalingPlanService._();

  static const _kPlan = 'scaling_plan_v1';
  static const _kBalance = 'scaling_vault_balance';
  static const _kPnlDate = 'scaling_pnl_date';
  static const _kPnlValue = 'scaling_pnl_value';
  static const _kOpenBal = 'scaling_open_balance';
  static const _kOpenDate = 'scaling_open_date';

  /// Native bridge: the AccessibilityService stores the last MT5 "Saldo"
  /// reading in a private prefs file; MainActivity returns it on demand.
  static const _nativeChannel =
      MethodChannel('com.ryyarf.finvanso/quick_block');

  // ---- Plan (the editable tier framework) --------------------------------

  Future<ScalingPlan> loadPlan() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kPlan);
    if (raw == null || raw.isEmpty) return ScalingPlan.seed();
    try {
      return ScalingPlan.fromJson(
          (jsonDecode(raw) as Map).cast<String, dynamic>());
    } catch (_) {
      return ScalingPlan.seed();
    }
  }

  Future<void> savePlan(ScalingPlan plan) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kPlan, jsonEncode(plan.toJson()));
  }

  /// Restore the seed framework (Rp1jt → Rp100jt).
  Future<void> resetPlan() => savePlan(ScalingPlan.seed());

  // ---- Vault balance ------------------------------------------------------

  Future<double> vaultBalance() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_kBalance) ?? 0;
  }

  Future<void> setVaultBalance(double value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_kBalance, value < 0 ? 0 : value);
  }

  // ---- Today's PnL (auto-resets on a new calendar day) --------------------

  String _today() {
    final n = DateTime.now();
    return '${n.year}-${n.month.toString().padLeft(2, '0')}-'
        '${n.day.toString().padLeft(2, '0')}';
  }

  Future<double> dailyPnl() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getString(_kPnlDate) != _today()) return 0; // stale → new day
    return prefs.getDouble(_kPnlValue) ?? 0;
  }

  Future<void> setDailyPnl(double value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kPnlDate, _today());
    await prefs.setDouble(_kPnlValue, value);
  }

  /// Apply a delta (used by manual entry and by auto-PnL detection).
  Future<double> addDailyPnl(double delta) async {
    final next = (await dailyPnl()) + delta;
    await setDailyPnl(next);
    return next;
  }

  Future<void> resetDailyPnl() => setDailyPnl(0);

  // ---- Opening balance & broker auto-PnL (realized) -----------------------

  /// Balance snapshotted at the start of today, or null if not set today.
  Future<double?> openingBalance() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getString(_kOpenDate) != _today()) return null;
    return prefs.getDouble(_kOpenBal);
  }

  Future<void> setOpeningBalance(double balance) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kOpenDate, _today());
    await prefs.setDouble(_kOpenBal, balance < 0 ? 0 : balance);
  }

  /// Fold a broker "Balance" reading into today's numbers. The account balance
  /// is the Vault (drives the active tier); realized daily PnL is that balance
  /// minus the day's opening balance (snapshotted on the first reading of the
  /// day). Returns the realized daily PnL.
  Future<double> applyBrokerBalance(double balance) async {
    await setVaultBalance(balance);
    var opening = await openingBalance();
    if (opening == null) {
      await setOpeningBalance(balance);
      opening = balance;
    }
    final pnl = balance - opening;
    await setDailyPnl(pnl);
    return pnl;
  }

  /// Read the latest Balance the native MT5 accessibility reader stored (if
  /// any) and fold it in. Returns the applied balance, or null when there is
  /// no fresh reading. Call this on dashboard load / refresh.
  Future<double?> syncFromBroker() async {
    if (!Platform.isAndroid) return null;
    try {
      final result = await _nativeChannel
          .invokeMethod<Map<dynamic, dynamic>>('getBrokerBalance');
      final bal = (result?['balance'] as num?)?.toDouble();
      if (bal == null) return null;
      await applyBrokerBalance(bal);
      return bal;
    } catch (_) {
      return null; // channel not wired / no reading yet
    }
  }

  // ---- Computed status ----------------------------------------------------

  /// The full engine result for the current balance + today's PnL. This is
  /// what the dashboard renders and what the auto-lock trigger reads
  /// ([ScalingStatus.shouldLock]).
  Future<ScalingStatus> status() async {
    final plan = await loadPlan();
    final balance = await vaultBalance();
    final pnl = await dailyPnl();
    return TierEngine(plan).evaluate(balance: balance, dailyPnl: pnl);
  }
}
