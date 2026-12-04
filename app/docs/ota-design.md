# Rancangan OTA AniDraw dan Landing Page

Status: **disetujui**. Progres:

- [x] `applicationId` baru dan tanda tangan rilis
- [x] CI: tes, build, tanda tangan, APK sebagai artifact
- [x] CI: unggah ke R2 dan `latest.json`
- [x] Subdomain aktif; aplikasi, admin, dan backend memakai domain baru
- [ ] URL file di database dan `R2_PUBLIC_URL` pindah ke domain baru
- [ ] Landing page
- [x] Fitur update di aplikasi (rilis nyata pertama masih perlu diuji)

## 1. Tujuan

- Pengguna mengunduh APK dari landing page, tanpa Play Store.
- Aplikasi mengecek versi baru, mengunduh APK, lalu membuka pemasang Android.
  Pengguna tetap menekan "Pasang"; Android tidak mengizinkan pemasangan diam-diam.
- APK dibuat dan diunggah ke Cloudflare R2 oleh CI.

## 2. Alur

```
tag v1.1.0 → GitHub Actions: analyze + test → build APK → tanda tangan
           → R2: releases/anidraw/v1.1.0/anidraw-1.1.0.apk
           → R2: releases/anidraw/latest.json   (diunggah paling akhir)

Landing page ─ baca latest.json → tombol unduh
Aplikasi     ─ baca latest.json → bandingkan versi → unduh → cek checksum → pasang
```

Tidak ada perubahan backend atau database.

## 3. Keputusan

| Hal | Keputusan |
|---|---|
| Pemicu rilis | Tag `v*` |
| Jenis update | Opsional; wajib bila versi terpasang < `minVersionCode` |
| Penyimpanan | Bucket R2 yang sekarang, folder `releases/`, domain baru |
| Hosting web | Cloudflare Worker (proyek `diagram-web-viewer`) |
| Domain | `furqonaugust.id` |
| `applicationId` | `id.furqonaugust.anidraw` |
| Tanda tangan | Keystore rilis dibuat dan disimpan pemilik |

## 4. Format `latest.json`

```json
{
  "versionName": "1.1.0",
  "versionCode": 10100,
  "minVersionCode": 10000,
  "apkUrl": "https://files.furqonaugust.id/releases/anidraw/v1.1.0/anidraw-1.1.0.apk",
  "sizeBytes": 52000000,
  "sha256": "<hex>",
  "releasedAt": "2026-12-05T00:00:00Z",
  "notes": ["Perbaikan skor lumba-lumba"]
}
```

- `versionCode = major*10000 + minor*100 + patch`, dihitung dari tag
  (minor dan patch maksimal 99).
- `latest.json` dikirim dengan `Cache-Control: no-cache`; APK boleh di-cache lama.
- Bucket perlu aturan CORS `GET` untuk domain website.

## 5. Aplikasi Flutter

Fitur baru `features/update/` (data, domain, presentation).

- Cek dilakukan saat Beranda dibuka. Gagal cek (offline) diabaikan tanpa
  mengganggu permainan.
- Dialog: versi, catatan rilis, ukuran; "Nanti" dan "Perbarui".
  Jika wajib, tombol "Nanti" tidak ada.
- Unduh dengan `dio` (sudah ada) ke folder cache, tampilkan progres.
- Verifikasi SHA-256 sebelum dipasang; berkas yang tidak cocok dihapus.
- Pemasangan: izin `REQUEST_INSTALL_PACKAGES`, `FileProvider`, dan intent
  pemasang. Dependensi untuk membaca versi, checksum, dan membuka pemasang
  dipilih saat implementasi.
- Tombol "Perbarui" hanya memproses sekali (pelajaran dari bug simpan ganda).
- Dialog update menyasar orang tua: bahasa sederhana, tidak muncul di tengah
  sesi menggambar.

## 6. CI (GitHub Actions, repo `capstone-project`)

1. Terpicu tag `v*`.
2. `flutter analyze` (gagal hanya bila ada error) dan `flutter test`.
3. Keystore dipulihkan dari secret; `key.properties` dibuat sementara.
4. `flutter build apk --release --target-platform android-arm,android-arm64`
   dengan `--build-name` dan `--build-number` dari tag.
5. Pastikan sertifikat APK sama dengan sidik jari keystore rilis.
6. Hitung SHA-256, unggah APK, lalu `latest.json`.
7. Tolak bila versi tersebut sudah pernah diunggah.

Secrets: `ANIDRAW_KEYSTORE_BASE64`, `ANIDRAW_KEYSTORE_PASSWORD`,
`ANIDRAW_KEY_ALIAS`, `R2_ACCOUNT_ID`, `R2_ACCESS_KEY_ID`,
`R2_SECRET_ACCESS_KEY`, `R2_BUCKET_NAME`. URL publik tertulis di workflow.
Token R2 khusus CI, izin tulis hanya ke bucket tersebut.

Build gagal di Gradle bila `key.properties` tidak ada saat release, agar APK
bertanda tangan debug tidak pernah terbit.

### Merilis

```bash
git tag v1.0.0 && git push origin v1.0.0
```

Nomor versi diambil dari tag (`tool/release_version.sh`); `version` di
`pubspec.yaml` tidak dipakai untuk rilis CI.

Sebelum membuat tag, perbarui `release.json` (`notes`, dan `minVersionCode`
bila update itu wajib). Tag `test-v1.2.3` mengunggah ke `releases/anidraw-test/`
tanpa menyentuh rilis asli. Versi yang sudah terbit tidak bisa ditimpa, dan
`latest.json` tidak bisa mundur ke versi lebih lama.

## 7. Website

| Rute | Isi |
|---|---|
| `/` | Landing page game |
| `/docs` | Halaman sambutan dokumentasi (isi `/` sekarang) |
| `/diagrams`, `/diagrams/:id` | Tetap |

Landing page: hero dengan maskot, deskripsi, fitur, tangkapan layar, tombol
unduh (versi, ukuran, tanggal dari `latest.json`), cara memasang APK, dan
syarat perangkat (Android 7.0+). Bahasa Indonesia, gaya redesain AniDraw
(biru, Baloo 2, Nunito). Tanpa bagian info tim atau kampus.

Worker perlu fallback SPA (`not_found_handling = "single-page-application"`)
agar `/docs` bisa dibuka langsung.

## 8. Pindah domain

Domain lama tertanam di aplikasi (URL backend), di data database (URL gambar),
di konfigurasi backend, admin panel, dan website. Karena itu:

1. Pasang domain baru **berdampingan** dengan yang lama (Cloudflare, R2, Vercel).
2. Ubah konfigurasi dan URL di database ke domain baru.
3. Pertahankan domain lama selama masih ada APK lama yang dipakai.

Subdomain:

| Subdomain | Isi | Pengganti |
|---|---|---|
| `anidraw.furqonaugust.id` | Landing page dan dokumentasi (Worker) | website viewer sekarang |
| `files.furqonaugust.id` | R2: gambar, model, APK, `latest.json` | `capstone-image.furqonaugust.site` |
| `api-anidraw.furqonaugust.id` | Backend (Vercel) | `backend-capstone.furqonaugust.site` |
| `admin-anidraw.furqonaugust.id` | Admin panel (Vercel) | domain admin sekarang |

Custom domain R2 harus berupa zona di akun Cloudflare yang sama dengan bucket.

## 9. Urutan pengerjaan

1. `furqonaugust.id` aktif di Cloudflare (pemilik membeli; konfigurasi dipandu).
2. Keystore rilis (pemilik).
3. Ganti `applicationId`, konfigurasi tanda tangan, URL baru.
4. Workflow CI dan rilis pertama `v1.0.0`.
5. Landing page.
6. Fitur update di aplikasi, diuji dengan rilis `v1.0.1`.

APK lama (debug, `com.example.app`) tidak bisa di-update: pengguna memasang
versi baru sebagai aplikasi terpisah, login lagi, lalu menghapus yang lama.
