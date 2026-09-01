# Finvanso

Aplikasi Flutter untuk membantu trader tetap **konsisten** — jurnal trading, kalender ekonomi, quick-block anti-overtrade, dan modul **Funded Traders** (pelacakan aturan prop firm + payout).

- **Package / Bundle ID:** `com.ryyarf.finvanso` (Android, iOS, macOS, Linux)
- **Backend:** local-first (SQLite) + Firebase (Auth & Firestore backup). Tidak ada server sendiri.

---

## Android Release Signing (Upload Play Store)

Signing **sudah terpasang**. Saat build release/AAB, aplikasi otomatis ditandatangani dengan keystore di bawah — tinggal upload hasilnya ke Play Console.

| Item | Nilai |
| --- | --- |
| Keystore file | `android/app/finvanso-release.jks` |
| Config file | `android/key.properties` |
| Key alias | `finvanso` |
| Store password | `ymcZn3G1P23epxWNKMyjWFn5xq1Q` |
| Key password | `ymcZn3G1P23epxWNKMyjWFn5xq1Q` |
| Validity | s/d 04 Jan 2054 (10.000 hari) |
| SHA-1 | `10:0C:F8:4E:DA:04:38:2C:91:E0:83:FA:12:18:96:8F:AA:BB:82:25` |
| SHA-256 | `CA:01:08:8A:A0:28:F1:5E:95:F5:A5:20:87:0F:DA:DE:53:0C:15:78:44:1A:F2:5C:C9:FD:A8:C8:4B:69:E8:CA` |

> ⚠️ **Simpan file `finvanso-release.jks` + password ini baik-baik.** Kalau hilang, kamu **tidak bisa** update aplikasi yang sama di Play Store selamanya. Backup ke tempat aman (Drive pribadi/password manager).
>
> `key.properties` dan `*.jks` sudah masuk `.gitignore` — **jangan commit ke repo publik.** Tabel kredensial ini ada di README atas permintaan pemilik project; hapus/pindahkan kalau repo dibuat publik.

### Build AAB untuk Play Store

```bash
flutter build appbundle --release
# Output: build/app/outputs/bundle/release/app-release.aab
```

### Build APK (uji manual di HP)

```bash
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

### Kalau perlu generate ulang keystore (mis. pindah laptop)

```bash
keytool -genkeypair -v \
  -keystore android/app/finvanso-release.jks \
  -alias finvanso -keyalg RSA -keysize 2048 -validity 10000 \
  -dname "CN=Finvanso, OU=Mobile, O=Finvanso, L=Jakarta, S=Jakarta, C=ID"
```
Lalu isi ulang `android/key.properties`:
```properties
storePassword=<store-password>
keyPassword=<key-password>
keyAlias=finvanso
storeFile=finvanso-release.jks
```

> Catatan: Play Console memakai **Play App Signing**. Keystore di atas adalah **upload key** kamu. Kalau nanti mau pakai Google Sign-In, daftarkan **SHA-1/SHA-256 di atas** (plus sertifikat dari Play App Signing) ke Firebase Console.

---

## Play Store — Akun Demo (App Access)

Play Console minta **akun uji** di bagian **App access** supaya reviewer bisa mengetes fitur yang butuh login (di app ini: **Backup & Restore cloud**). Akun demo sudah dibuat di Firebase project `finvanso-app`:

| Field | Nilai |
| --- | --- |
| Email | `demo@finvanso.app` |
| Password | `FinvansoDemo2026!` |
| UID | `ygYjHOyFRtUYSBK6I8mFuDcLs793` |

**Isian di Play Console → App access → "All or some functionality is restricted":**
- **Name/flow:** `Login (fitur Backup & Restore cloud)`
- **Username:** `demo@finvanso.app`
- **Password:** `FinvansoDemo2026!`
- **Instructions:**
  > Sebagian besar fitur (jurnal trading, akun funded, kalender ekonomi) dapat diakses tanpa login. Untuk menguji fitur cloud: buka **Profil → Backup & Restore → Login**, masuk dengan akun demo di atas, lalu coba "Backup ke Cloud" / "Restore dari Cloud".

> ⚠️ **Jangan hapus** user demo ini di Firebase Console, dan pastikan provider **Email/Password tetap aktif** — kalau tidak, review Play Store bisa gagal login.

---

## Firebase

Sudah dikonfigurasi via `flutterfire configure` (project `finvanso-app`). File terkait:
- `lib/firebase_options.dart`
- `android/app/google-services.json`
- `ios/Runner/GoogleService-Info.plist`

**Tetap di plan Spark (gratis).** Yang dipakai hanya:
- **Firebase Auth** — email/password + anonymous (gratis, unlimited user).
- **Cloud Firestore** — 1 dokumen backup per user di `backups/{uid}` (dipakai hanya saat backup/restore manual → jauh di bawah kuota gratis).

### Security Rules (WAJIB dipasang)

Paste isi `firestore.rules` ke **Firebase Console → Firestore → Rules → Publish**. Rule ini mengunci backup agar **hanya pemiliknya (UID yang login)** yang bisa baca/tulis.

---

## Social Login (Google & Apple)

Kode sudah siap (`auth_service.dart` → `signInWithGoogle()` / `signInWithApple()`, tombol di halaman login). Tapi **config native belum lengkap** karena `google-services.json`/`GoogleService-Info.plist` di-generate sebelum provider diaktifkan. Agar tombol benar-benar jalan:

### Google Sign-In
1. **Firebase Console → Project Settings → Android app** → tambahkan fingerprint:
   - Upload key SHA-1: `10:0C:F8:4E:DA:04:38:2C:91:E0:83:FA:12:18:96:8F:AA:BB:82:25`
   - SHA-256: `CA:01:08:8A:A0:28:F1:5E:95:F5:A5:20:87:0F:DA:DE:53:0C:15:78:44:1A:F2:5C:C9:FD:A8:C8:4B:69:E8:CA`
   - (Setelah upload ke Play, tambahkan juga SHA-1 **Play App Signing** dari Play Console.)
   - SHA-1 debug (untuk `flutter run`): `keytool -list -v -keystore ~/.android/debug.keystore -storepass android -keypass android | grep SHA1`
2. **Re-generate config** biar OAuth client masuk:
   ```bash
   flutterfire configure --project=finvanso-app
   ```
   Ini memperbarui `google-services.json` + `GoogleService-Info.plist` (kini berisi `CLIENT_ID`/`REVERSED_CLIENT_ID`).
3. **iOS**: tambahkan URL scheme = `REVERSED_CLIENT_ID` (dari `GoogleService-Info.plist`) ke `ios/Runner/Info.plist`:
   ```xml
   <key>CFBundleURLTypes</key>
   <array>
     <dict>
       <key>CFBundleURLSchemes</key>
       <array><string>com.googleusercontent.apps.XXXXXX</string></array>
     </dict>
   </array>
   ```

### Apple Sign-In
1. **Apple Developer** → App ID `com.ryyarf.finvanso` → aktifkan capability **Sign in with Apple**.
2. **Xcode** (`ios/Runner.xcworkspace`) → target Runner → Signing & Capabilities → **+ Capability → Sign in with Apple**. Ini membuat `Runner.entitlements`.
3. **Firebase Console → Authentication → Apple** → pastikan Service ID / config terisi (untuk flow non-iOS opsional).
4. Tombol Apple otomatis hanya muncul di iOS/macOS.

> Sampai langkah di atas selesai, tombol Google/Apple akan menampilkan pesan error yang ramah (tidak crash). **Email/Password + Anonymous sudah langsung jalan** begitu provider-nya diaktifkan di Console.

---

## Arsitektur Data

- **Sumber kebenaran = SQLite lokal** (`lib/core/services/local_database.dart`). Data lama dari SharedPreferences dimigrasi otomatis sekali jalan.
- **Backup/Restore** (`backup_service.dart`) = snapshot semua data → gzip → blob.
  - **Cloud** (login): ke Firestore `backups/{uid}`.
  - **File**: `.fvbackup` (offline, tanpa login) via share/import.
- Menu: **Profil → Backup & Restore**.

---

## Menjalankan

```bash
flutter pub get
flutter run
```
