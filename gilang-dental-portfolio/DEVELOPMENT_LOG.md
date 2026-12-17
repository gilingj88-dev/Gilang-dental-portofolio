# Development Log
## 2026-12-17
- Prototipe website dibuat, desain dark brutalism, logo GJ, data CV ID/EN dimasukkan.
- Disiapkan migrasi database awal (skema, RLS, storage, kategori awal). Belum dijalankan pada project Supabase mana pun.
- Ditulis panel admin `public/admin/index.html`: login email/password + reset password, cek admin via `is_admin()`, profil + foto, kategori (tambah/ubah/urut/sembunyi/hapus dengan pemindahan kasus), kasus (CRUD, status, featured, konfirmasi publikasi, foto cover/before/after/galeri, trash/restore/hapus permanen), media (unggah, kompres, hapus metadata, trash, hapus permanen dengan cek pemakaian).
## Known issues
- Panel admin BELUM diuji terhadap Supabase asli.
- Website publik belum membaca data dari Supabase; CV belum ada editornya; inline editing, bilingual dari database, storage dashboard lengkap, bulk upload, website settings belum dibuat.
- Tombol unduh CV belum berfungsi. Mode edit hanya demo.
## Next steps
- Buat repo GitHub dan project Supabase klien, jalankan migrasi, uji RLS.
- Bangun login admin dan CMS (profil, kasus, kategori, CV, media).
