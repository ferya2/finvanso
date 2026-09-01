import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../services/block_history_service.dart';

class BlockHistoryPage extends StatefulWidget {
  const BlockHistoryPage({super.key});

  @override
  State<BlockHistoryPage> createState() => _BlockHistoryPageState();
}

class _BlockHistoryPageState extends State<BlockHistoryPage> {
  static const _primary = Color(0xFF6366F1);

  List<BlockHistoryEntry> _entries = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final entries = await BlockHistoryService.instance.getEntries();
    if (!mounted) return;
    setState(() {
      _entries = entries;
      _loading = false;
    });
  }

  Future<void> _confirmClear() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Semua Riwayat?'),
        content: const Text('Riwayat tidak dapat dikembalikan setelah dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Hapus',
              style: TextStyle(color: Color(0xFFEF4444)),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await BlockHistoryService.instance.clear();
    await _load();
  }

  String _formatDate(DateTime dt) =>
      DateFormat('EEE, d MMM yyyy').format(dt);

  String _formatTimeRange(DateTime start, DateTime end) {
    final fmt = DateFormat('HH:mm');
    return '${fmt.format(start)} → ${fmt.format(end)}';
  }

  String _formatDuration(Duration d) {
    if (d.inHours > 0) {
      final m = d.inMinutes.remainder(60);
      return m > 0 ? '${d.inHours} jam $m menit' : '${d.inHours} jam';
    }
    return '${d.inMinutes} menit';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF0A0A0A) : const Color(0xFFF5F5F7);
    final cardColor = isDark ? const Color(0xFF1A1A1A) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A1A);
    final subtext = isDark ? Colors.grey[500] : Colors.grey[600];

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        iconTheme: IconThemeData(color: textColor),
        title: Text(
          'Riwayat Block',
          style: TextStyle(
            color: textColor,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          if (_entries.isNotEmpty)
            IconButton(
              icon: Icon(Icons.delete_outline_rounded, color: textColor),
              onPressed: _confirmClear,
              tooltip: 'Hapus semua',
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: _primary))
          : _entries.isEmpty
              ? _buildEmpty(textColor, subtext)
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  itemCount: _entries.length,
                  itemBuilder: (context, index) {
                    return _buildEntry(
                      _entries[index],
                      cardColor: cardColor,
                      textColor: textColor,
                      subtext: subtext,
                    );
                  },
                ),
    );
  }

  Widget _buildEmpty(Color textColor, Color? subtext) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: _primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child:
                  const Icon(Icons.history_rounded, color: _primary, size: 40),
            ),
            const SizedBox(height: 20),
            Text(
              'Belum Ada Riwayat',
              style: TextStyle(
                color: textColor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Setiap sesi Quick Block yang Anda aktifkan akan tercatat di sini.',
              textAlign: TextAlign.center,
              style: TextStyle(color: subtext, fontSize: 13, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEntry(
    BlockHistoryEntry entry, {
    required Color cardColor,
    required Color textColor,
    required Color? subtext,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.shield_rounded,
                    color: _primary, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _formatDate(entry.startsAt),
                      style: TextStyle(
                        color: textColor,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${_formatTimeRange(entry.startsAt, entry.endsAt)} '
                      '• ${_formatDuration(entry.duration)}',
                      style: TextStyle(color: subtext, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: entry.packages.map((p) {
              return Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _primary.withValues(alpha: 0.25),
                  ),
                ),
                child: Text(
                  entry.labelFor(p),
                  style: TextStyle(color: textColor, fontSize: 11),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
