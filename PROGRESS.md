# 📊 Finvanso — Progress Report

_Update: 19 Agustus 2026_

Ringkasan progress fitur baru: **Funded Traders**, migrasi **SQLite**, **Firebase Auth**, **Backup & Restore**, dan **signing Play Store**.

---

## ✅ Status Ringkas

| # | Fitur | Status | Catatan |
|---|-------|--------|---------|
| 1 | Modul **Funded Traders** (engine data-driven + xlsx export) | ✅ Selesai | Teruji unit test |
| 2 | Migrasi storage → **SQLite** (+ migrasi otomatis dari prefs) | ✅ Selesai | API service tetap sama |
| 3 | **Firebase Auth** (email/password + anonymous) | ✅ Selesai | Butuh aktifkan provider di Console |
| 4 | **Backup & Restore** (cloud Firestore + file `.fvbackup`) | ✅ Selesai | Menu di Profil |
| 5 | **Signing Android** (keystore + AAB siap upload) | ✅ Selesai | Build AAB diverifikasi |
| 6 | Package/Bundle ID `com.ryyarf.finvanso` semua platform | ✅ Selesai | Android/iOS/macOS/Linux |
| 7 | **Google & Apple Sign-In** (kode + tombol) | ✅ Kode siap | Butuh config native — lihat README "Social Login" |
| 8 | **Fix build Android** (Kotlin 2.3.0, compilerOptions DSL, minSdk 24) | ✅ Selesai | Wajib untuk Firebase |
| — | Publish Firestore rules + aktifkan Auth di Console | 🔲 **Tugas kamu** | Lihat "Yang Perlu Kamu Lakukan" |
| — | Register SHA-1 + re-run `flutterfire configure` (Google/Apple) | 🔲 **Tugas kamu** | Agar tombol Google/Apple jalan |

---

## 1. Modul Funded Traders ✅

Engine **data-driven**: prop firm = config, bukan hardcode. Seed **WMT 510Zero** ($5k/$10k/$25k/$50k).

- **Model:** `funded_rule.dart`, `prop_firm.dart`, `funded_account.dart`, `funded_trade.dart`
- **Engine:** `funded_rules_engine.dart` → evaluasi breach / consistency / behavioral, konsistensi 20%, kesiapan payout
- **Export:** `funded_xlsx_exporter.dart` → `.xlsx` 4 tab (dashboard/rules/journal/consistency) sesuai spec
- **UI:** `lib/core/views/screens/funded/` (home, form akun, dashboard detail, form trade)
- **Entry:** kartu "Funded Traders" di homepage

## 2. Storage SQLite ✅

- `local_database.dart` — doc-store (`id + data JSON + updated_at + deleted`), 3 tabel: `trading_journals`, `funded_accounts`, `funded_trades`
- **Migrasi otomatis** data lama dari SharedPreferences (sekali jalan, data lama tidak hilang)
- `TradingJournalService` & `FundedAccountService` dipindah ke SQLite — **API publik tidak berubah**, UI tidak tersentuh
- Desktop didukung via `sqflite_common_ffi`

## 3. Firebase Auth ✅

- `auth_service.dart` — register/login email-password, anonymous, reset password, logout, pesan error ramah (Indonesia)
- `main.dart` — `Firebase.initializeApp` + attach cloud backup store
- UI login: `lib/core/views/screens/auth/login_page.dart`

## 4. Backup & Restore ✅

- `backup_service.dart` — export semua data → gzip blob; import = merge last-write-wins
- `firestore_backup_store.dart` — simpan 1 blob per user di `backups/{uid}` (aman via security rules)
- **UI:** `lib/core/views/screens/backup/backup_restore_page.dart`
  - Ringkasan data device
  - Login / logout
  - **Cloud:** Backup ke Cloud / Restore dari Cloud (butuh login)
  - **File:** Export `.fvbackup` / Import (offline, tanpa login)
- **Entry:** Profil → Backup & Restore

**Skenario ganti device:** HP lama → Backup ke Cloud → HP baru login akun sama → Restore. Data hanya bisa dibuka pemilik (dikunci UID).

## 5. Signing Play Store ✅

- Keystore: `android/app/finvanso-release.jks` (alias `finvanso`)
- `android/key.properties` (gitignored) + `build.gradle.kts` → release otomatis ditandatangani
- `minSdk = 23` (syarat Firebase)
- **Kredensial keystore ada di `README.md`** (atas permintaan kamu)
- Build: `flutter build appbundle --release` → `build/app/outputs/bundle/release/app-release.aab`

---

## 🔲 Yang Perlu Kamu Lakukan (Firebase Console)

1. **Aktifkan Auth**: Console → Authentication → Sign-in method → aktifkan **Email/Password** dan **Anonymous**.
2. **Publish Security Rules**: Console → Firestore → Rules → paste isi `firestore.rules` → **Publish**.  
   ⚠️ Tanpa ini, cloud backup akan ditolak (atau malah terbuka — bahaya).
3. **Pastikan plan Spark** (gratis, tanpa kartu) → tidak mungkin kena tagihan.
4. **Upload AAB** ke Play Console (`app-release.aab`) — signing sudah kepasang.

---

## 🚫 Quick Block — dinonaktifkan untuk rilis pertama

Fitur Quick Block memicu **izin sensitif** yang butuh deklarasi + video demo di Play Console (Accessibility Service, QUERY_ALL_PACKAGES, PACKAGE_USAGE_STATS, SYSTEM_ALERT_WINDOW, special-use foreground service) — dan Accessibility untuk app-blocker berisiko ditolak. Untuk rilis pertama, fitur ini **dinonaktifkan** (bukan dihapus):

- Izin + `<service>` di `AndroidManifest.xml` **dikomentari** (tinggal buka komentar untuk re-enable).
- Entry point Quick Block disembunyikan dari **Beranda** & **Profil**.
- Kode Dart/Kotlin Quick Block tetap ada di repo.
- Bagian Accessibility dihapus dari privacy policy agar cocok dengan app yang dirilis.

**Re-enable nanti:** buka komentar di manifest → kembalikan menu di homepage/profil → lengkapi deklarasi "Sensitive app permissions" + "Foreground service" + video demo di Play Console.

---

## ⏳ Follow-up (Opsional, Belum Dikerjakan)

- **Google / Apple Sign-In** — SHA-1 sudah ada di `README.md`, tinggal daftar ke Firebase + tambah `google_sign_in`.
- **Auto-backup berkala** (sekarang manual).
- **Sync 2-arah realtime** funded/journal (sekarang backup manual + Google Sheet untuk journal pribadi).
- Migrasi model funded ke kolom SQLite ternormalisasi (sekarang doc-store JSON — cukup untuk skala saat ini).

---

## 🧪 Verifikasi

- `flutter analyze lib` → **0 error** (hanya 3 info lama di file yang tidak disentuh).
- `flutter test test/funded_export_test.dart` → **3/3 lulus** (engine + generate xlsx).
- Build AAB release → **sukses & tertandatangani** (lihat log).

## 📦 Dependencies Baru

`excel`, `share_plus`, `path_provider`, `sqflite`, `sqflite_common_ffi`, `path`, `firebase_core`, `firebase_auth`, `cloud_firestore`, `file_picker`.
