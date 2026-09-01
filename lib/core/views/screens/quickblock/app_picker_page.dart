import 'package:flutter/material.dart';

import '../../../models/blocked_app.dart';
import '../../../services/quick_block_service.dart';

class AppPickerPage extends StatefulWidget {
  final Set<String> initiallySelected;

  const AppPickerPage({super.key, this.initiallySelected = const {}});

  @override
  State<AppPickerPage> createState() => _AppPickerPageState();
}

class _AppPickerPageState extends State<AppPickerPage> {
  static const _primary = Color(0xFF6366F1);

  final TextEditingController _searchController = TextEditingController();
  late final Set<String> _selected;
  List<InstalledApp> _apps = const [];
  bool _loading = true;
  String _query = '';
  bool _hideSystem = true;

  @override
  void initState() {
    super.initState();
    _selected = {...widget.initiallySelected};
    _searchController.addListener(() {
      setState(() => _query = _searchController.text.trim().toLowerCase());
    });
    _load();
  }

  Future<void> _load() async {
    try {
      final apps = await QuickBlockService.instance.getInstalledApps();
      if (!mounted) return;
      setState(() {
        _apps = apps;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<InstalledApp> get _filtered {
    return _apps.where((app) {
      if (_hideSystem && app.isSystemApp) return false;
      if (_query.isEmpty) return true;
      return app.appName.toLowerCase().contains(_query) ||
          app.packageName.toLowerCase().contains(_query);
    }).toList();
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
          'Pilih Aplikasi',
          style: TextStyle(
            color: textColor,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          TextButton(
            onPressed: _selected.isEmpty
                ? null
                : () => Navigator.pop(context, _selected.toList()),
            child: Text(
              'Simpan (${_selected.length})',
              style: TextStyle(
                color: _selected.isEmpty ? subtext : _primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: Container(
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(16),
              ),
              child: TextField(
                controller: _searchController,
                style: TextStyle(color: textColor),
                decoration: InputDecoration(
                  hintText: 'Cari aplikasi...',
                  hintStyle: TextStyle(color: subtext),
                  prefixIcon: Icon(Icons.search_rounded, color: subtext),
                  border: InputBorder.none,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Switch(
                  value: _hideSystem,
                  onChanged: (v) => setState(() => _hideSystem = v),
                  activeTrackColor: _primary,
                ),
                Text(
                  'Sembunyikan aplikasi sistem',
                  style: TextStyle(color: subtext, fontSize: 13),
                ),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(
                    child: CircularProgressIndicator(color: _primary),
                  )
                : _filtered.isEmpty
                    ? Center(
                        child: Text(
                          'Tidak ada aplikasi ditemukan',
                          style: TextStyle(color: subtext),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                        itemCount: _filtered.length,
                        itemBuilder: (context, index) {
                          final app = _filtered[index];
                          final checked = _selected.contains(app.packageName);
                          return _buildAppTile(
                            app: app,
                            checked: checked,
                            cardColor: cardColor,
                            textColor: textColor,
                            subtext: subtext,
                            onTap: () => setState(() {
                              if (checked) {
                                _selected.remove(app.packageName);
                              } else {
                                _selected.add(app.packageName);
                              }
                            }),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppTile({
    required InstalledApp app,
    required bool checked,
    required Color cardColor,
    required Color textColor,
    required Color? subtext,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(14),
        border: checked
            ? Border.all(color: _primary, width: 1.5)
            : Border.all(color: Colors.transparent),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              SizedBox(
                width: 40,
                height: 40,
                child: app.icon != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.memory(app.icon!, fit: BoxFit.contain),
                      )
                    : Container(
                        decoration: BoxDecoration(
                          color: _primary.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.apps_rounded, color: _primary),
                      ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      app.appName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      app.packageName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: subtext, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Icon(
                checked
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: checked ? _primary : subtext,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
