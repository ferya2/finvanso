# 🤖 AI PR Reviewer & Discussion Bot

Asisten **CI/CD code & AppSec review** tanpa server, dibangun di atas **GitHub
Actions** + **Groq API** (default model `openai/gpt-oss-120b`, bisa diganti).
Mengaudit Pull Request aplikasi mobile
(Flutter/Dart, Kotlin, Swift, React Native) untuk bug logika, anti-pattern
state-management, dan risiko OWASP Mobile — sekaligus mendukung diskusi teknis
dua arah langsung di dalam thread PR.

> Berjalan di repo [Finvanso](../README.md) sebagai dogfooding: bot ini me-review
> PR dari aplikasi mobile sungguhan.

---

## ✨ Fitur

- **Review PR terstruktur.** Saat PR dibuka/di-update, bot mem-posting *GitHub
  Pull Request Review* (bukan sekadar komentar issue) berisi ringkasan + temuan
  **inline per baris** dengan label severity `[HIGH]/[MEDIUM]/[LOW]`. Balasan
  bot ditulis dalam Bahasa Inggris.
- **Fokus AppSec mobile.** System prompt diarahkan ke kerentanan khas mobile:
  API key/token hardcoded, penyimpanan lokal tak aman, deep link tak divalidasi,
  leak controller/stream, `BuildContext` lintas async gap, rebuild mahal.
- **Diskusi `@ai_finvanso` dua arah.** Sebut `@ai_finvanso` di komentar PR (umum maupun inline di
  thread diff) dengan pertanyaan atau permintaan refactor — bot menjawab
  kontekstual memakai diff PR + riwayat komentar.
- **Zero infrastruktur & gratis.** Jalan penuh di runner GitHub Actions dengan
  **standard library Python saja** (`urllib`, `json`) — nol dependency, nol
  `pip install` — plus tier inferensi gratis Groq.

---

## 🏗️ Arsitektur

```text
Developer                     GitHub Actions                   Groq Cloud
═════════                     ══════════════                   ══════════

 PR dibuka / di-update  ──▶   ai-pr-review.yml   ──┐
 komentar @ai_finvanso  ──▶   ai-discuss.yml     ──┼── diff + prompt ──▶  Groq
                                                   │                     (gpt-oss-120b,
 review / balasan       ◀──   (python stdlib)    ◀─┴──── jawaban ───────   JSON mode)
```

| Workflow | Trigger | Aksi |
|---|---|---|
| [`ai-pr-review.yml`](../.github/workflows/ai-pr-review.yml) | `pull_request` (opened/synchronize/reopened) + `workflow_dispatch` | Review terstruktur + inline comment |
| [`ai-discuss.yml`](../.github/workflows/ai-discuss.yml) | `issue_comment`, `pull_request_review_comment` + `workflow_dispatch` | Balas mention `@ai_finvanso` |

| Script | Peran |
|---|---|
| [`scripts/ai_common.py`](../scripts/ai_common.py) | HTTP helper, ambil diff, parser diff, panggil Groq, guard injection |
| [`scripts/ai_review.py`](../scripts/ai_review.py) | Minta JSON temuan → validasi baris → posting review |
| [`scripts/ai_discuss.py`](../scripts/ai_discuss.py) | Baca event → kumpulkan konteks → balas di tempat |

---

## 🔐 Desain keamanan (bagian paling penting)

Bot ini sengaja dibangun dengan beberapa keputusan keamanan eksplisit:

1. **`pull_request`, bukan `pull_request_target`.** Trigger review tidak
   mengekspos secrets ke kode dari fork luar. Konsekuensinya PR dari fork tidak
   di-review-dengan-AI — ini **disengaja**, bukan bug. (Alur normal: branch →
   PR di repo yang sama, secrets tersedia.)
2. **Least-privilege token.** `contents: read` + `pull-requests: write` (plus
   `issues: write` untuk balas komentar umum). Tidak lebih.
3. **Bot tidak berwenang.** Review selalu `event: COMMENT` — **tidak pernah**
   `APPROVE` / `REQUEST_CHANGES`. Jadi walau ada prompt-injection, bot tak bisa
   nge-gate / meloloskan PR.
4. **Anti prompt-injection.** Diff & komentar dibungkus sebagai **DATA**, dengan
   instruksi sistem yang eksplisit melarang menuruti perintah yang ada di
   dalamnya (lihat `INJECTION_GUARD`).
5. **Anti-loop.** Komentar dari akun Bot di-skip, jadi balasan bot sendiri tidak
   memicu dirinya lagi.
6. **Hemat & tahan rate-limit.** Diff dipotong di 12k karakter; `concurrency`
   membatalkan run lama saat ada push baru ke PR yang sama.

---

## ⚙️ Setup

1. **API key Groq** — daftar gratis di [console.groq.com](https://console.groq.com),
   buat API key.
2. **Simpan sebagai secret** — repo → *Settings → Secrets and variables →
   Actions → New repository secret*:
   - `GROQ_API_KEY` = API key tadi.
3. *(Opsional)* **Ganti model** tanpa ubah kode — set *Variables* →
   `GROQ_MODEL` (default `openai/gpt-oss-120b`). Berguna karena Groq
   sesekali men-deprecate model.

Tidak ada langkah lain — tidak ada server, tidak ada `pip install`.

---

## 🚀 Cara pakai

- **Review otomatis:** buka PR, atau push commit baru ke branch PR. Bot
  mem-posting review dalam beberapa detik.
- **Tanya / diskusi:** balas di PR sambil menyebut `@ai_finvanso`, contoh:
  - Di komentar umum: `@ai_finvanso kenapa perubahan di auth_service ini berisiko?`
  - Di thread inline (tombol *Reply* pada komentar di baris diff): `@ai_finvanso kasih
    versi yang pakai mounted check dong`

> Mention yang dipakai adalah `@ai_finvanso` — **bukan** `@ai` (itu user GitHub
> asli yang akan ter-notify). Underscore juga bukan karakter username GitHub
> yang valid, jadi mention ini dijamin tidak pernah nge-ping akun siapa pun.

**Picu manual (`workflow_dispatch`).** Kalau event GitHub telat/stuck diproses
(mis. tepat setelah Actions di-enable ulang), jalankan dari tab *Actions → pilih
workflow → Run workflow*:

- **AI PR Review** → isi `pr_number` → review ulang PR tsb.
- **AI PR Discussion** → isi `pr_number` → jawab komentar `@ai_finvanso` terakhir di PR tsb.
- Via CLI: `gh workflow run ai-pr-review.yml -f pr_number=3`

---

## 🗺️ Status & rencana

- [x] Fase 1 — MVP review (1 komentar ringkas)
- [x] Fase 2 — review terstruktur + inline comment per baris
- [x] Fase 3 — diskusi `@ai_finvanso` (komentar umum + thread inline)
- [x] Fase 4 — dokumentasi + hardening keamanan
- [ ] Lanjutan — dukungan fork via workflow terpisah bertoken minimal; dedup
      review antar-run; ringkasan severity di PR summary.

---

## ⚠️ Batasan

Review dibantu AI bersifat **advisory** — bisa ada false positive dan sesekali
halusinasi; **bukan pengganti** SAST tool atau review manusia. Diff dikirim ke
pihak ketiga (Groq), jadi **jangan dipakai pada kode privat/klien** — hanya repo
yang memang boleh diproses eksternal.
