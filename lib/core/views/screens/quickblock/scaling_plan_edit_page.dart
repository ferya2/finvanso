import 'package:flutter/material.dart';

import '../../../models/tier_plan.dart';
import '../../../services/scaling_plan_service.dart';

/// Editor for the dynamic tier framework. Add / edit / delete / reorder tiers
/// and reset to the seed plan. Persists immediately via [ScalingPlanService].
class ScalingPlanEditPage extends StatefulWidget {
  const ScalingPlanEditPage({super.key});

  @override
  State<ScalingPlanEditPage> createState() => _ScalingPlanEditPageState();
}

class _ScalingPlanEditPageState extends State<ScalingPlanEditPage> {
  static const _primary = Color(0xFF6366F1);
  static const _danger = Color(0xFFEF4444);

  final _service = ScalingPlanService.instance;
  ScalingPlan _plan = ScalingPlan.seed();
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final plan = await _service.loadPlan();
    if (!mounted) return;
    setState(() {
      _plan = plan;
      _loading = false;
    });
  }

  String _rp(num v) {
    final s = v.round().abs().toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return '${v < 0 ? '-' : ''}Rp${buf.toString()}';
  }

  Future<void> _persist(List<TierPlan> tiers) async {
    // Renumber order to match the current list position.
    final renumbered = [
      for (var i = 0; i < tiers.length; i++) tiers[i].copyWith(order: i)
    ];
    final next = _plan.copyWith(tiers: renumbered);
    setState(() => _plan = next);
    await _service.savePlan(next);
  }

  Future<void> _editTier(TierPlan? existing) async {
    final result = await showModalBottomSheet<TierPlan>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _TierEditor(tier: existing, nextOrder: _plan.tiers.length),
    );
    if (result == null) return;
    final list = [..._plan.sorted];
    final idx = list.indexWhere((t) => t.id == result.id);
    if (idx >= 0) {
      list[idx] = result;
    } else {
      list.add(result);
    }
    list.sort((a, b) => a.minBalance.compareTo(b.minBalance));
    await _persist(list);
  }

  Future<void> _delete(TierPlan t) async {
    final list = _plan.sorted.where((e) => e.id != t.id).toList();
    await _persist(list);
  }

  Future<void> _resetDefault() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset ke rencana default?'),
        content: const Text(
            'Semua tier yang kamu ubah akan dikembalikan ke framework awal (Rp1jt → Rp100jt).'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Reset', style: TextStyle(color: _danger))),
        ],
      ),
    );
    if (ok == true) {
      await _service.resetPlan();
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF0A0A0A) : const Color(0xFFF5F5F7);
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A1A);
    final sub = isDark ? Colors.grey[500] : Colors.grey[600];
    final tiers = _plan.sorted;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        iconTheme: IconThemeData(color: textColor),
        title: Text('Edit Rencana Tier',
            style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            tooltip: 'Reset default',
            icon: Icon(Icons.restart_alt_rounded, color: textColor),
            onPressed: _resetDefault,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: _primary,
        onPressed: () => _editTier(null),
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('Tambah Tier', style: TextStyle(color: Colors.white)),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: _primary))
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
              children: [
                Text(
                  'Susun fase compounding-mu sendiri. Engine memilih tier dari saldo Vault.',
                  style: TextStyle(color: sub, fontSize: 13),
                ),
                const SizedBox(height: 12),
                if (tiers.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: Text('Belum ada tier. Tap "Tambah Tier".',
                          style: TextStyle(color: sub)),
                    ),
                  ),
                ...tiers.map((t) => _tierCard(isDark, textColor, sub, t)),
              ],
            ),
    );
  }

  Widget _tierCard(bool isDark, Color textColor, Color? sub, TierPlan t) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Text(t.label,
                style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 15)),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: _primary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text('${t.lotMultiplier}× lot',
                  style: const TextStyle(
                      color: _primary,
                      fontSize: 10,
                      fontWeight: FontWeight.bold)),
            ),
            const Spacer(),
            IconButton(
              icon: const Icon(Icons.edit_rounded, color: _primary, size: 20),
              onPressed: () => _editTier(t),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded,
                  color: _danger, size: 20),
              onPressed: () => _delete(t),
            ),
          ]),
          Text(
            '${_rp(t.minBalance)} – ${t.maxBalance == null ? "∞" : _rp(t.maxBalance!)}',
            style: TextStyle(color: sub, fontSize: 12),
          ),
          const SizedBox(height: 2),
          Text(
            'Target ${_rp(t.dailyTarget)} • Max loss ${_rp(t.maxDailyLoss)}',
            style: TextStyle(color: sub, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

/// Bottom-sheet form for one tier.
class _TierEditor extends StatefulWidget {
  final TierPlan? tier;
  final int nextOrder;
  const _TierEditor({required this.tier, required this.nextOrder});

  @override
  State<_TierEditor> createState() => _TierEditorState();
}

class _TierEditorState extends State<_TierEditor> {
  static const _primary = Color(0xFF6366F1);
  late final TextEditingController _label;
  late final TextEditingController _min;
  late final TextEditingController _max;
  late final TextEditingController _target;
  late final TextEditingController _maxLoss;
  late final TextEditingController _lot;

  @override
  void initState() {
    super.initState();
    final t = widget.tier;
    _label = TextEditingController(text: t?.label ?? 'Phase ${widget.nextOrder + 1}');
    _min = TextEditingController(text: t == null ? '' : t.minBalance.round().toString());
    _max = TextEditingController(
        text: t?.maxBalance == null ? '' : t!.maxBalance!.round().toString());
    _target =
        TextEditingController(text: t == null ? '' : t.dailyTarget.round().toString());
    _maxLoss =
        TextEditingController(text: t == null ? '' : t.maxDailyLoss.round().toString());
    _lot = TextEditingController(text: (t?.lotMultiplier ?? 1).toString());
  }

  @override
  void dispose() {
    for (final c in [_label, _min, _max, _target, _maxLoss, _lot]) {
      c.dispose();
    }
    super.dispose();
  }

  double _num(TextEditingController c) =>
      double.tryParse(c.text.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;

  void _save() {
    final t = widget.tier;
    final result = TierPlan(
      id: t?.id ?? 'tier-${DateTime.now().microsecondsSinceEpoch}',
      label: _label.text.trim().isEmpty ? 'Tier' : _label.text.trim(),
      minBalance: _num(_min),
      maxBalance: _max.text.trim().isEmpty ? null : _num(_max),
      dailyTarget: _num(_target),
      maxDailyLoss: _num(_maxLoss),
      lotMultiplier: _num(_lot) == 0 ? 1 : _num(_lot),
      order: t?.order ?? widget.nextOrder,
    );
    Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final card = isDark ? const Color(0xFF1A1A1A) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black;
    return Padding(
      padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: BoxDecoration(
          color: card,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.tier == null ? 'Tambah Tier' : 'Edit Tier',
                  style: TextStyle(
                      color: textColor,
                      fontSize: 18,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              _field(_label, 'Nama fase', textColor, isText: true),
              _field(_min, 'Saldo minimum (Rp)', textColor),
              _field(_max, 'Saldo maksimum (Rp) — kosong = tanpa batas', textColor),
              _field(_target, 'Target harian (Rp)', textColor),
              _field(_maxLoss, 'Max loss harian (Rp)', textColor),
              _field(_lot, 'Lot multiplier (mis. 2 atau 1.5)', textColor),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: _save,
                  child: const Text('Simpan',
                      style: TextStyle(color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(TextEditingController c, String label, Color textColor,
      {bool isText = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: c,
        keyboardType: isText
            ? TextInputType.text
            : const TextInputType.numberWithOptions(decimal: true),
        style: TextStyle(color: textColor),
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          isDense: true,
        ),
      ),
    );
  }
}
