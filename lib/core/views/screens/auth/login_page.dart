import 'package:flutter/material.dart';

import '../../../services/auth_service.dart';

const _accent = Color(0xFF6366F1);
const _accentEnd = Color(0xFF8B5CF6);
const _danger = Color(0xFFEF4444);
const _success = Color(0xFF10B981);

class LoginPage extends StatefulWidget {
  final bool isEntry;
  const LoginPage({super.key, this.isEntry = false});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with TickerProviderStateMixin {
  final _auth = AuthService.instance;
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _emailFocus = FocusNode();
  final _passFocus = FocusNode();

  bool _register = false;
  bool _obscure = true;
  bool _busy = false;

  // ── Animations ──
  late final AnimationController _enterCtrl;
  late final Animation<double> _fadeAnim;

  late final AnimationController _toggleCtrl;

  @override
  void initState() {
    super.initState();
    _enterCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnim = CurvedAnimation(parent: _enterCtrl, curve: Curves.easeOut);
    _toggleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );

    _enterCtrl.forward();
  }

  @override
  void dispose() {
    _enterCtrl.dispose();
    _toggleCtrl.dispose();
    _email.dispose();
    _password.dispose();
    _emailFocus.dispose();
    _passFocus.dispose();
    super.dispose();
  }

  // ── Helpers ──
  Color _sub(bool d) => d ? const Color(0xFF1E1E2E) : const Color(0xFFF0F0F5);
  Color _text(bool d) => d ? Colors.white : const Color(0xFF1A1A1A);
  Color? _muted(bool d) => d ? Colors.grey[400] : Colors.grey[600];
  Color _cardBorder(bool d) =>
      d ? const Color(0xFF2A2A3A) : const Color(0xFFE5E7EB);

  // ── Auth logic ──
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    _unfocus();
    setState(() => _busy = true);
    final res = _register
        ? await _auth.registerEmail(_email.text, _password.text)
        : await _auth.signInEmail(_email.text, _password.text);
    if (!mounted) return;
    setState(() => _busy = false);
    if (res.ok) {
      if (!widget.isEntry) Navigator.pop(context, true);
    } else {
      _snack(res.message ?? 'Gagal', _danger);
    }
  }

  Future<void> _anon() => _social(_auth.signInAnonymously);
  Future<void> _google() => _social(_auth.signInWithGoogle);

  Future<void> _social(Future<AuthResult> Function() fn) async {
    _unfocus();
    setState(() => _busy = true);
    final res = await fn();
    if (!mounted) return;
    setState(() => _busy = false);
    if (res.ok) {
      if (!widget.isEntry) Navigator.pop(context, true);
    } else {
      _snack(res.message ?? 'Gagal', _danger);
    }
  }

  Future<void> _forgot() async {
    final email = _email.text.trim();
    if (email.isEmpty) {
      _snack('Isi email dulu untuk reset password.', _danger);
      return;
    }
    final res = await _auth.sendPasswordReset(email);
    if (!mounted) return;
    _snack(
      res.message ?? (res.ok ? 'Terkirim.' : 'Gagal'),
      res.ok ? _success : _danger,
    );
  }

  void _unfocus() {
    _emailFocus.unfocus();
    _passFocus.unfocus();
  }

  void _snack(String m, Color c) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(m, style: const TextStyle(fontSize: 14)),
        backgroundColor: c,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _toggleMode() {
    _unfocus();
    _toggleCtrl.forward(from: 0.0);
    setState(() {
      _register = !_register;
      _password.clear();
    });
  }

  // ── Bottom sheet konfirmasi lanjut tanpa akun ──
  void _showAnonSheet() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _AnonConfirmSheet(
        isDark: isDark,
        onConfirm: () {
          Navigator.pop(context);
          _anon();
        },
        onCancel: () => Navigator.pop(context),
      ),
    );
  }

  // ──────────────────────────── BUILD ────────────────────────────

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: AnimatedBuilder(
        animation: _enterCtrl,
        builder: (context, child) {
          return Opacity(
            opacity: _fadeAnim.value,
            child: Transform.translate(
              offset: Offset(0, 24 * (1 - _fadeAnim.value)),
              child: child,
            ),
          );
        },
        child: CustomScrollView(
          slivers: [
            // ── Header with gradient ──
            SliverToBoxAdapter(child: _buildHeader(isDark)),

            // ── Form body ──
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                child: Form(
                  key: _formKey,
                  child: ScaleTransition(
                    scale: Tween<double>(begin: 0.985, end: 1.0).animate(
                      CurvedAnimation(
                        parent: _toggleCtrl,
                        curve: Curves.easeOutCubic,
                      ),
                    ),
                    alignment: Alignment.topCenter,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 32),
                        // Title
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          child: Text(
                            _register ? 'Buat Akun Baru' : 'Selamat Datang',
                            key: ValueKey(_register),
                            style: TextStyle(
                              color: _text(isDark),
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          child: Text(
                            _register
                                ? 'Daftar untuk backup & sinkron data antar-device.'
                                : 'Masuk untuk backup & restore data kamu di cloud.',
                            key: ValueKey(_register),
                            style: TextStyle(
                              color: _muted(isDark),
                              fontSize: 14,
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),

                        // ── Email field ──
                        _buildField(
                          isDark: isDark,
                          controller: _email,
                          focusNode: _emailFocus,
                          label: 'Email',
                          icon: Icons.email_rounded,
                          keyboardType: TextInputType.emailAddress,
                          autofillHints: const [AutofillHints.email],
                          validator: (v) {
                            final s = v?.trim() ?? '';
                            if (s.isEmpty) return 'Email wajib diisi';
                            if (!s.contains('@') || !s.contains('.')) {
                              return 'Format email tidak valid';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),

                        // ── Password field ──
                        _buildField(
                          isDark: isDark,
                          controller: _password,
                          focusNode: _passFocus,
                          label: 'Password',
                          icon: Icons.lock_rounded,
                          obscure: _obscure,
                          suffix: IconButton(
                            icon: Icon(
                              _obscure
                                  ? Icons.visibility_rounded
                                  : Icons.visibility_off_rounded,
                              color: _muted(isDark),
                              size: 20,
                            ),
                            onPressed: () =>
                                setState(() => _obscure = !_obscure),
                          ),
                          validator: (v) {
                            if ((v ?? '').isEmpty) {
                              return 'Password wajib diisi';
                            }
                            if ((v ?? '').length < 6) {
                              return 'Minimal 6 karakter';
                            }
                            return null;
                          },
                        ),

                        // ── Forgot password ──
                        if (!_register)
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: _busy ? null : _forgot,
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 8,
                                ),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: const Text(
                                'Lupa password?',
                                style: TextStyle(
                                  color: _accent,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        const SizedBox(height: 8),

                        // ── Primary button ──
                        _buildPrimaryButton(isDark),
                        const SizedBox(height: 16),

                        // ── Toggle login/register ──
                        Center(
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            transitionBuilder: (child, anim) =>
                                FadeTransition(opacity: anim, child: child),
                            child: Row(
                              key: ValueKey(_register),
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _register
                                      ? 'Sudah punya akun? '
                                      : 'Belum punya akun? ',
                                  style: TextStyle(
                                    color: _muted(isDark),
                                    fontSize: 14,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: _busy ? null : _toggleMode,
                                  child: Text(
                                    _register ? 'Masuk' : 'Daftar',
                                    style: const TextStyle(
                                      color: _accent,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // ── Divider ──
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                height: 1,
                                color: _cardBorder(isDark),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              child: Text(
                                'atau',
                                style: TextStyle(
                                  color: _muted(isDark),
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Container(
                                height: 1,
                                color: _cardBorder(isDark),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // ── Google button ──
                        _buildProviderButton(
                          isDark: isDark,
                          label: 'Lanjutkan dengan Google',
                          onTap: _busy ? null : _google,
                          leading: const _GoogleG(),
                        ),
                        const SizedBox(height: 14),

                        // ── Lanjut tanpa akun ──
                        Center(
                          child: GestureDetector(
                            onTap: _busy ? null : _showAnonSheet,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    'Lanjut tanpa akun',
                                    style: TextStyle(
                                      color: _text(isDark),
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Data tetap di device, tidak bisa di-backup',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: _muted(isDark),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Header ──
  Widget _buildHeader(bool isDark) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        24,
        MediaQuery.of(context).padding.top + 16,
        24,
        32,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [const Color(0xFF1A1A2E), const Color(0xFF16162A)]
              : [const Color(0xFF6366F1), const Color(0xFF8B5CF6)],
        ),
      ),
      child: Column(
        children: [
          // Logo
          Container(
            width: 80,
            height: 80,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(24),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.asset(
                isDark
                    ? 'assets/images/FinvansoWhite.png'
                    : 'assets/images/FinvansoBlack.png',
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [_accent, _accentEnd],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(
                    Icons.account_balance_wallet_rounded,
                    color: Colors.white,
                    size: 40,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Finvanso',
            style: TextStyle(
              color: isDark ? Colors.white : Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Kelola keuangan trading kamu',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  // ── Text field ──
  Widget _buildField({
    required bool isDark,
    required TextEditingController controller,
    required FocusNode focusNode,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    List<String>? autofillHints,
    bool obscure = false,
    Widget? suffix,
    String? Function(String?)? validator,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: _sub(isDark),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _cardBorder(isDark), width: 1),
      ),
      child: TextFormField(
        controller: controller,
        focusNode: focusNode,
        keyboardType: keyboardType,
        autofillHints: autofillHints,
        obscureText: obscure,
        style: TextStyle(color: _text(isDark), fontSize: 15),
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: _muted(isDark), size: 20),
          suffixIcon: suffix,
          labelStyle: TextStyle(color: _muted(isDark), fontSize: 14),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
        ),
        validator: validator,
      ),
    );
  }

  // ── Primary button ──
  Widget _buildPrimaryButton(bool isDark) {
    return SizedBox(
      height: 56,
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [_accent, _accentEnd]),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: _accent.withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: _busy ? null : _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            disabledBackgroundColor: Colors.transparent,
          ),
          child: _busy
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2.5,
                  ),
                )
              : AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: Text(
                    _register ? 'Daftar' : 'Masuk',
                    key: ValueKey(_register),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  // ── Social provider button ──
  Widget _buildProviderButton({
    required bool isDark,
    required String label,
    required VoidCallback? onTap,
    required Widget leading,
  }) {
    return SizedBox(
      height: 56,
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          backgroundColor: _sub(isDark),
          side: BorderSide(color: _cardBorder(isDark), width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            leading,
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                color: _text(isDark),
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Google "G" mark ──
class _GoogleG extends StatelessWidget {
  const _GoogleG();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(5),
      ),
      child: const Text(
        'G',
        style: TextStyle(
          color: Color(0xFF4285F4),
          fontSize: 15,
          fontWeight: FontWeight.bold,
          height: 1.0,
        ),
      ),
    );
  }
}

// ── Anon confirm bottom sheet ──
class _AnonConfirmSheet extends StatelessWidget {
  final bool isDark;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  const _AnonConfirmSheet({
    required this.isDark,
    required this.onConfirm,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1A2E) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? const Color(0xFF2A2A3A) : const Color(0xFFE5E7EB),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey[700] : Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 28),

              // Icon
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: _accent.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.cloud_off_rounded,
                  color: _accent,
                  size: 36,
                ),
              ),
              const SizedBox(height: 20),

              // Title
              Text(
                'Lanjut Tanpa Akun?',
                style: TextStyle(
                  color: isDark ? Colors.white : const Color(0xFF1A1A1A),
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),

              // Description
              Text(
                'Data kamu tetap aman di device ini. Namun, kamu tidak bisa backup atau sinkron data ke cloud.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 28),

              // Buttons
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: OutlinedButton(
                        onPressed: onCancel,
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(
                            color: isDark
                                ? const Color(0xFF3A3A4A)
                                : const Color(0xFFD1D5DB),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(
                          'Kembali',
                          style: TextStyle(
                            color: isDark
                                ? Colors.white
                                : const Color(0xFF374151),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [_accent, _accentEnd],
                          ),
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: _accent.withValues(alpha: 0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: onConfirm,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text(
                            'Ya, Lanjutkan',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
