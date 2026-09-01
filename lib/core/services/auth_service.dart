import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

/// Result of an auth attempt with a user-friendly (Indonesian) message.
class AuthResult {
  final bool ok;
  final String? message;
  final User? user;
  const AuthResult(this.ok, {this.message, this.user});
}

/// Thin wrapper over FirebaseAuth. Only email/password + anonymous are wired
/// today (zero extra platform config); Google/Apple can be added later without
/// touching callers.
class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  bool _googleInitialized = false;

  /// Server client ID (OAuth client tipe "Web") dari Firebase Console.
  ///
  /// Di Android, google_sign_in mewajibkan nilai ini untuk menghasilkan
  /// ID token Google. Ambil dari:
  ///   Google Cloud Console → APIs & Services → Credentials →
  ///   "Web client (auto created by Google Service)" (`xxx.apps.googleusercontent.com`)
  /// lalu tempel di bawah. Biarkan kosong ('') jika hanya menarget iOS/macOS.
  static const String googleServerClientId =
      '230332588366-mlk1hhc511hjg10uaeqvkisnqe96p3dr.apps.googleusercontent.com';

  User? get currentUser => _auth.currentUser;

  /// True only for a real (non-anonymous) signed-in account.
  bool get isLoggedIn =>
      _auth.currentUser != null && !_auth.currentUser!.isAnonymous;

  bool get isAnonymous => _auth.currentUser?.isAnonymous ?? false;

  String? get uid => _auth.currentUser?.uid;
  String? get email => _auth.currentUser?.email;
  String? get displayName => _auth.currentUser?.displayName;

  /// A friendly display name: provider name → email prefix → "Guest" when not
  /// signed in with a real account (anonymous or logged out).
  String get displayLabel {
    if (!isLoggedIn) return 'Guest';
    final n = displayName;
    if (n != null && n.trim().isNotEmpty) return n.trim();
    final e = email;
    if (e != null && e.contains('@')) return e.split('@').first;
    return 'Trader';
  }

  Stream<User?> authState() => _auth.authStateChanges();

  Future<AuthResult> registerEmail(String email, String password) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
          email: email.trim(), password: password);
      return AuthResult(true, user: cred.user);
    } on FirebaseAuthException catch (e) {
      return AuthResult(false, message: _friendly(e));
    } catch (e) {
      return AuthResult(false, message: 'Gagal mendaftar: $e');
    }
  }

  Future<AuthResult> signInEmail(String email, String password) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
          email: email.trim(), password: password);
      return AuthResult(true, user: cred.user);
    } on FirebaseAuthException catch (e) {
      return AuthResult(false, message: _friendly(e));
    } catch (e) {
      return AuthResult(false, message: 'Gagal masuk: $e');
    }
  }

  Future<AuthResult> signInAnonymously() async {
    return const AuthResult(
      false,
      message: 'Anda harus login sebagai administrator untuk mengakses aplikasi.',
    );
  }

  // ---- Google -----------------------------------------------------------

  Future<void> _ensureGoogleInit() async {
    if (_googleInitialized) return;
    await GoogleSignIn.instance.initialize(
      // fall back ke konfigurasi native bila tidak diisi
      serverClientId: googleServerClientId.isEmpty ? null : googleServerClientId,
    );
    _googleInitialized = true;
  }

  Future<AuthResult> signInWithGoogle() async {
    try {
      if (!GoogleSignIn.instance.supportsAuthenticate()) {
        return const AuthResult(false,
            message: 'Google Sign-In tidak didukung di platform ini.');
      }
      await _ensureGoogleInit();
      final account = await GoogleSignIn.instance.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) {
        return const AuthResult(false,
            message: 'Gagal mengambil token Google. Cek konfigurasi OAuth.');
      }
      final credential = GoogleAuthProvider.credential(idToken: idToken);
      final userCred = await _auth.signInWithCredential(credential);
      return AuthResult(true, user: userCred.user);
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return const AuthResult(false, message: 'Login Google dibatalkan.');
      }
      return AuthResult(false,
          message: 'Google Sign-In gagal: ${e.description ?? e.code.name}');
    } on FirebaseAuthException catch (e) {
      return AuthResult(false, message: _friendly(e));
    } catch (e) {
      return AuthResult(false, message: 'Gagal login Google: $e');
    }
  }

  // ---- Apple ------------------------------------------------------------

  Future<AuthResult> signInWithApple() async {
    try {
      final rawNonce = _generateNonce();
      final hashedNonce = _sha256(rawNonce);
      final appleCred = await SignInWithApple.getAppleIDCredential(
        scopes: const [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: hashedNonce,
      );
      final oauth = OAuthProvider('apple.com').credential(
        idToken: appleCred.identityToken,
        rawNonce: rawNonce,
      );
      final userCred = await _auth.signInWithCredential(oauth);
      return AuthResult(true, user: userCred.user);
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) {
        return const AuthResult(false, message: 'Login Apple dibatalkan.');
      }
      return AuthResult(false, message: 'Apple Sign-In gagal: ${e.message}');
    } on FirebaseAuthException catch (e) {
      return AuthResult(false, message: _friendly(e));
    } catch (e) {
      return AuthResult(false, message: 'Gagal login Apple: $e');
    }
  }

  String _generateNonce([int length = 32]) {
    const chars =
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._';
    final rand = Random.secure();
    return List.generate(length, (_) => chars[rand.nextInt(chars.length)])
        .join();
  }

  String _sha256(String input) =>
      sha256.convert(utf8.encode(input)).toString();

  Future<AuthResult> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return const AuthResult(true, message: 'Email reset password terkirim.');
    } on FirebaseAuthException catch (e) {
      return AuthResult(false, message: _friendly(e));
    } catch (e) {
      return AuthResult(false, message: 'Gagal: $e');
    }
  }

  Future<void> signOut() => _auth.signOut();

  String _friendly(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'user-disabled':
        return 'Akun dinonaktifkan.';
      case 'user-not-found':
        return 'Akun tidak ditemukan.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau password salah.';
      case 'email-already-in-use':
        return 'Email sudah terdaftar. Coba masuk.';
      case 'weak-password':
        return 'Password terlalu lemah (min 6 karakter).';
      case 'operation-not-allowed':
      case 'admin-restricted-operation':
        return 'Metode login ini belum diaktifkan di Firebase Console.';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba lagi nanti.';
      default:
        return e.message ?? 'Terjadi kesalahan (${e.code}).';
    }
  }
}
