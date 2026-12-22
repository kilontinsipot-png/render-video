# Render Video Bang TW

Render video pakai GitHub Actions + ffmpeg, gratis di repo ini.

## Cara pakai
1. Buka tab **Actions** -> **Render Video Bang TW** -> **Run workflow**.
2. Pilih mode:
   - `ringan` : buat versi 720p + versi ringan 480p (gampang diunduh)
   - `loop10menit` : looping mulus tepat 10 menit
   - `gabung-audio` : video di-loop mengikuti lagu sampai lagu selesai
3. Isi `video_url` (dan `audio_url` untuk gabung-audio), atau upload file ke folder `input/` lalu render jalan sendiri.
4. Hasilnya diunduh dari **Artifacts: hasil-render** di halaman run tersebut (tersimpan 14 hari).

Catatan: file di repo ini private. Jangan upload file di atas 100 MB ke repo, pakai URL untuk file besar.
