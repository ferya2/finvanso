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

## CI/CD — Auto-Deploy ke Play Store (GitHub Actions)

Workflow [`.github/workflows/deploy-play-store.yml`](.github/workflows/deploy-play-store.yml) otomatis mem-build AAB **release-signed** dan mengunggahnya ke Play Store.

| Pemicu | Aksi |
| --- | --- |
| Push git tag `v*` (mis. `v1.0.1`) | Build → upload ke **closed testing (Alpha)** + attach `finvanso-vX.Y.Z.apk` ke GitHub Release |
| Actions → *Run workflow* → `track: closed` | Build → upload ulang ke **closed testing (Alpha)** (redeploy manual) |
| Actions → *Run workflow* → `track: production` | **Promote** build yang sudah ada di Alpha → **production** (tanpa rebuild) |

> Track closed testing di app ini = **Alpha** (`alpha`). Alur yang disarankan: **tag `v*` → tes di closed testing → puas → Run workflow `production`**. Yang naik ke production adalah build yang **persis** kamu tes (promote via fastlane, bukan build ulang).
>
> ⚠️ **Production masih terkunci** sampai Google memberi **akses produksi** (akun personal wajib selesaikan syarat closed testing dulu — umumnya 12 tester + 14 hari, lalu apply). Sebelum di-approve, `track: production` akan ditolak API. Sampai itu, pakai `track: closed` / tag saja.
>
> `versionName` **dan** `versionCode` diambil langsung dari `pubspec.yaml` (`X.Y.Z+N`), yang di-bump otomatis oleh semantic-release (lihat section *Auto-Versioning*). Build di CI tidak meng-override versi.

### Setup sekali di awal (WAJIB, dilakukan pemilik akun)

**1. Upload manual 1× dulu.** Google Play API tidak bisa membuat app baru & enrollment Play App Signing terjadi di upload pertama. Buat app `com.ryyarf.finvanso` di Play Console, lalu upload `app-release.aab` (versionCode 2) ke track internal **secara manual** sekali.

**2. Buat Service Account + aktifkan API.**
- [Google Cloud Console](https://console.cloud.google.com) → project yang sama dengan Play → **APIs & Services** → enable **Google Play Android Developer API**.
- **IAM & Admin → Service Accounts** → *Create* → buka service account → **Keys → Add key → JSON** → download.
- [Play Console](https://play.google.com/console) → **Users and permissions** → *Invite user* → masukkan email service account → beri akses rilis (Release apps to testing/production).

**3. Isi GitHub Secrets** (repo → *Settings → Secrets and variables → Actions → New repository secret*):

| Secret | Cara isi |
| --- | --- |
| `PLAY_SERVICE_ACCOUNT_JSON` | tempel **seluruh isi** file JSON service account |
| `KEYSTORE_BASE64` | hasil `base64 -i android/app/finvanso-release.jks \| pbcopy` (macOS) |
| `STORE_PASSWORD` | `ymcZn3G1P23epxWNKMyjWFn5xq1Q` |
| `KEY_PASSWORD` | `ymcZn3G1P23epxWNKMyjWFn5xq1Q` |
| `KEY_ALIAS` | `finvanso` |

```bash
# encode keystore ke base64 untuk secret KEYSTORE_BASE64 (macOS):
base64 -i android/app/finvanso-release.jks | pbcopy   # sudah tercopy, tinggal paste
```

### Cara rilis setelah setup

```bash
# Rilis ke closed testing (Alpha):
git tag v1.0.1 && git push origin v1.0.1

# Naik ke production (nanti, setelah akses produksi di-approve & puas tes closed):
#   GitHub → tab Actions → "Deploy to Play Store" → Run workflow → track: production
```

> **Catatan versionCode:** `versionCode` = build number di `pubspec.yaml` (bagian `+N`). Pastikan `+N` di pubspec **lebih tinggi** dari versionCode tertinggi yang pernah kamu upload manual, kalau tidak build baru ditolak Play. Angka ini naik otomatis tiap rilis via semantic-release.
>
> **Jangan pernah commit** `android/play-service-account.json` — sudah masuk `.gitignore`. Secret hanya hidup di GitHub Secrets.

---

## Auto-Versioning (semantic-release + Conventional Commits)

Kamu **tidak perlu `git tag` manual** lagi. Versi & tag dibuat otomatis dari pesan commit.

Workflow [`.github/workflows/release.yml`](.github/workflows/release.yml) jalan tiap push ke `main`:
1. Analisa commit sejak rilis terakhir → tentukan versi berikutnya.
2. Update `version:` di [pubspec.yaml](pubspec.yaml) + tulis `CHANGELOG.md`, commit balik (`[skip ci]`).
3. Bikin tag `vX.Y.Z` + GitHub Release.
4. Tag `vX.Y.Z` memicu [deploy-play-store.yml](.github/workflows/deploy-play-store.yml) → build & upload ke **closed testing (Alpha)**.

### Format commit (Conventional Commits)

| Prefix commit | Efek versi | Contoh |
| --- | --- | --- |
| `fix: ...` | patch — `1.0.0 → 1.0.1` | `fix: perbaiki crash saat backup kosong` |
| `feat: ...` | minor — `1.0.0 → 1.1.0` | `feat: tambah export xlsx funded` |
| `feat!: ...` atau footer `BREAKING CHANGE:` | major — `1.0.0 → 2.0.0` | `feat!: ganti skema database` |
| `chore:` / `docs:` / `refactor:` / `test:` / `ci:` | **tidak** rilis | `docs: update README` |

> Yang di-update di `pubspec.yaml`: **semver (`X.Y.Z`) DAN build number (`+N`, naik +1 tiap rilis)**. `pubspec.yaml` jadi satu-satunya sumber versi — CI build langsung dari sini, jadi `versionName` & `versionCode` di Play persis ikut nilai ini. Lihat [scripts/set_pubspec_version.sh](scripts/set_pubspec_version.sh).

### Setup sekali di awal

**1. Buat Personal Access Token (PAT).** Tag yang dibuat `GITHUB_TOKEN` bawaan **tidak** memicu workflow lain, jadi deploy tak akan jalan tanpa PAT.
- GitHub → *Settings → Developer settings → Fine-grained tokens* → *Generate new token*.
- Repository access: **Only select repositories** → repo ini.
- Permissions: **Contents = Read and write**, **Pull requests = Read and write**.
- Simpan sebagai secret repo bernama **`RELEASE_PAT`** (*Settings → Secrets and variables → Actions*).

**2. Bootstrap versi awal (sekali).** Supaya semantic-release tahu titik mulai = `1.0.0`, buat baseline tag di commit sekarang:
```bash
git tag v1.0.0 && git push origin v1.0.0
```
> ⚠️ Push tag ini **langsung memicu deploy** build `1.0.0` (versionCode = build number di pubspec, saat ini `+3`) ke Alpha. Itu memang yang diinginkan untuk rilis otomatis pertama. Pastikan `+3` di atas versionCode tertinggi yang sudah pernah kamu upload manual; kalau belum mau deploy, tunda langkah ini sampai file workflow sudah di `main`.

### Cara pakai sehari-hari

```bash
git commit -m "feat: tambah filter tanggal di jurnal"
git push origin main
# → release.yml jalan → v1.1.0 dibuat → deploy ke Alpha otomatis
```

Tidak perlu tag manual lagi. Naik ke production tetap manual & sadar: Actions → *Run workflow* → `track: production` (setelah akses produksi di-approve).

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
