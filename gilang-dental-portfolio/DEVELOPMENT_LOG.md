# Development Log
## 2026-12-17
- Prototipe website: dark brutalism, logo GJ, data CV ID/EN.
- Skema database diterapkan ke Supabase klien; advisor keamanan dicek (sisa 1 peringatan disengaja: is_admin() untuk role authenticated).
- Panel admin ditulis: login, profil, kategori, kasus, media. Belum diuji terhadap Supabase.
- Deploy Vercel (project gilang-dental-portofolio, tim ling-87eb). config.js dibuat saat build dari env var SUPABASE_URL dan SUPABASE_PUBLISHABLE_KEY (Build Command di pengaturan project Vercel).
- Admin gilingj88@gmail.com didaftarkan. Uji manual oleh pengguna: login, edit profil, foto profil, tambah kasus draft dengan cover/before/after berhasil tersimpan.
- Uji RLS sebagai anon: kasus draft 0, case_media 0, admin_users 0, update/delete ditolak. Ditemukan metadata media draft terbaca anon, ditutup dengan migrasi 0002.
- Website publik disambungkan ke Supabase: profil, kategori, kasus published (cover/galeri/before-after dari storage). Mode edit demo lama dihapus, tombol Admin mengarah ke /admin/. Diuji di Chromium headless dengan data tiruan (desktop & 390px, tanpa error konsol, tanpa overflow horizontal); belum diuji terhadap data Supabase asli.
- Diperbaiki: foto profil meluber menutupi teks hero.
- Masalah commit GitHub web (HTTP 400) teratasi dengan login di jendela InPrivate (cookie browser).
- CV dipindah ke database (6 bagian, 17 entri ID/EN; supabase/seed_cv.sql). Tab CV di admin: edit/tambah/hapus/urutkan bagian dan entri, sembunyikan bagian, unggah/ganti/lepas CV PDF per bahasa (site_settings.cv_pdf). Website membaca CV dari database (fallback ke teks bawaan) dan tombol Unduh CV memakai PDF tersebut. Diuji dengan data tiruan di Chromium headless; ditemukan dan diperbaiki bug Simpan bagian yang ikut mengambil kolom entri.
## Known issues
- File di bucket public-media tetap bisa dibuka lewat URL langsung bila path-nya diketahui (path acak, tidak bisa dilist). Perbaikan penuh: simpan foto draft di bucket privat dan pindahkan saat publish.
- Leaked password protection Supabase belum aktif.
- Akun admin belum dibuat. Panel admin belum diuji.
- 
## Next steps
- Buat akun admin, uji panel admin, deploy ke Vercel, sambungkan website publik ke database.
