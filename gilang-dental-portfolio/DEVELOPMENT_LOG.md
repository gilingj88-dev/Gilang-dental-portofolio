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
- Foto kasus baru disimpan di bucket private-media (migrasi 0003). Website dan admin memakai signed URL (website 6 jam, admin 1 jam). Pengunjung hanya bisa membuat signed URL untuk foto kasus published+dikonfirmasi. Diuji: SQL sebagai anon dengan data sementara (draft tersembunyi, published terlihat; di-rollback) dan Chromium headless dengan data tiruan.
- Uji pengguna: alamat produksi https://gilang-dental-portofolio.vercel.app terbuka tanpa login Vercel (jendela InPrivate). Uji foto privat dengan data asli: published terlihat publik, draft tidak. Data tes dibersihkan (tersisa foto profil + 2 PDF CV).
- SEO: title, meta description, canonical, Open Graph + Twitter card (og.jpg 1200x630), favicon SVG/PNG + apple-touch-icon dari logo GJ, JSON-LD Person, robots.txt (disallow /admin/), sitemap.xml. Meta bersifat statis di HTML (crawler/WhatsApp tidak menjalankan JavaScript); bila profil berubah besar, perbarui juga meta dan og.jpg.
- Tombol bahasa ID|EN dan tema (ikon matahari/bulan, SVG) dipindah ke header; bahasa aktif disorot; pilihan tema disimpan (localStorage gjt) dan diterapkan di <head> sebelum render agar tidak berkedip. Diperbaiki: klik tema pertama tidak berefek bagi perangkat dengan setelan sistem terang. Footer kini hanya nama, copyright, Admin. File verifikasi Google Search Console ditambahkan (public/google0d16eda90efa4393.html, jangan dihapus). Diuji desktop 1100px dan HP 390px.
- Info singkat di bawah biografi (profiles.facts, migrasi 0004): Almamater dan Pengalaman Klinis, ID/EN, dapat diedit/ditambah/dihapus di tab Profil (maks 6). Diuji 1000px dan 390px.
- Ikon garis neon (SVG, bukan logo resmi) di tombol WhatsApp (chat + gagang telepon) dan Email (amplop); WhatsApp dibuka di tab baru. Baris tombol aksi dibungkus flex agar sejajar dan berjarak (sebelumnya tidak sejajar dan menempel di HP).
- Transisi antar halaman: overlay neon (tang mencabut gigi, kilatan, bar progres) ~0,8 dtk, fade masuk/keluar, halaman berganti saat overlay menutup. Tidak berjalan saat load pertama; dimatikan untuk prefers-reduced-motion; klik beruntun aman (timer di-reset). Diuji frame per frame di Chromium headless, tema malam/siang.
- Logo diganti: GJ heksagon -> huruf G dan J yang membentuk gigi (G cyan/--n3, J --accent, bayangan offset --n2, kilau --n1 berkedip). Mengikuti tema gelap/terang lewat variabel CSS. favicon.svg, favicon-32.png, apple-touch-icon.png, icon-512.png dan logo di og.jpg diperbarui. Diuji header 1100px dan 390px, tema malam/siang.
- Foto profil di Home dibuat close up: dibungkus .pwrap/.pfr (overflow hidden), foto bawaan diganti foto close up baru (480x600), img .pimg object-fit cover tanpa zoom (foto profil di Admin sebaiknya sudah dipotong close up 4:5), kolom foto desktop 240px, HP maks 220px, stiker "drg." miring di pojok kiri bawah. Diuji 1100px dan 390px.
- Tombol Admin di footer dihapus. Akses admin kini tersembunyi: logo GJ di kiri bawah footer adalah tautan ke /admin/ (tanpa tanda visual, kursor biasa, aria-label "Admin"). /admin/ tetap dilindungi login. Diuji klik di 390px.
- Halaman login admin: tombol "Kembali ke website" (ke ../), kartu login brutalis (border 3px, bayangan magenta, logo GJ gigi), ornamen gigi neon bergerak di latar (hanya saat mode login, body.lg; dimatikan untuk prefers-reduced-motion). Diuji 1100px dan 390px.
- Statistik di panel admin (migrasi 0005): kartu penyimpanan file (% dari 1 GB paket Free, ukuran, jumlah file, sisa; plus database dari 500 MB) dan pengunjung (hari ini, 7 hari, 30 hari, total). Pengunjung = id acak per browser (localStorage gjv) dicatat sekali per hari lewat RPC track_visit; tabel site_visits tanpa policy (hanya lewat fungsi); admin_stats() hanya untuk is_admin(). Browser yang pernah membuka panel admin (localStorage gja) tidak dihitung. Diuji: anon ditolak admin_stats dan tidak bisa membaca site_visits; panggilan ganda di hari yang sama tetap 1 baris; tampilan 1100px dan 390px.
## Known issues
- Penghitung pengunjung bisa digelembungkan oleh orang yang sengaja memanggil RPC track_visit dengan id acak; cukup untuk statistik kasar.
- Foto kasus lama (diunggah sebelum migrasi 0003) masih di public-media dan bisa dibuka lewat URL langsung bila path diketahui. Foto CV PDF dan foto profil memang publik.
- Signed URL yang sudah dibagikan tetap berlaku sampai kedaluwarsa (maks 6 jam) walau kasus di-unpublish.
- Advisor: is_published_media() dapat dipanggil anon (disengaja; hanya mengembalikan boolean).
- Leaked password protection Supabase belum aktif.
- Akun admin belum dibuat. Panel admin belum diuji.
- 
## Next steps
- Buat akun admin, uji panel admin, deploy ke Vercel, sambungkan website publik ke database.
