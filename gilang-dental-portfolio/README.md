# Dental Portfolio — drg. Gilang Juliansyah Saputra

Website portofolio dokter gigi. Tampilan: dark brutalism, ornamen gigi neon, bilingual ID/EN.

## Isi repository
- `public/index.html` — website publik. Profil, kategori, dan kasus published dimuat dari Supabase; CV masih statis (bilingual).
- `public/admin/index.html` — panel admin (login, profil, kategori, kasus, media).
- `public/config.js` — dibuat otomatis saat deploy dari Environment Variables Vercel (`SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY`).
- `supabase/migrations/` — skema database, RLS, storage, data awal (0001) dan pembatasan baca media (0002). Keduanya sudah diterapkan.
- `public/og.jpg`, `public/favicon*`, `public/robots.txt`, `public/sitemap.xml` — SEO dan preview link.
- `vercel.json` — build command pembuat config.js, security headers, noindex untuk /admin.
- `PROJECT_CONTEXT.md`, `DEVELOPMENT_LOG.md` — konteks dan progres.
- `.env.example` — nama variabel lingkungan (tanpa nilai asli).

## Langkah setup
1. Buat akun admin: Supabase Dashboard, Authentication, Users, Add user (email + password).
2. Daftarkan sebagai admin lewat SQL Editor: jalankan baris `insert into public.admin_users` di akhir `0001_init.sql` dengan email admin.
3. Hubungkan repository ke Vercel, Output Directory `public`.
4. Buka `/admin/` dan login.

## Keamanan
Jangan commit `.env`, service role key, atau password database.
