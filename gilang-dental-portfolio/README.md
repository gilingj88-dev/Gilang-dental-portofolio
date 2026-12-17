# Dental Portfolio — drg. Gilang Juliansyah Saputra

Website portofolio dokter gigi. Tampilan: dark brutalism, ornamen gigi neon, bilingual ID/EN.

## Isi repository
- `public/index.html` — website saat ini (statis, satu file). Data CV asli; kasus klinis masih contoh.
- `supabase/migrations/0001_init.sql` — skema database, RLS, storage, data awal.
- `public/admin/index.html` — panel admin (login, profil, kategori, kasus, media). Belum diuji, butuh Supabase.
- `public/config.js` — URL dan publishable key Supabase (isi setelah project dibuat).
- `vercel.json` — security headers dan noindex untuk /admin.
- `PROJECT_CONTEXT.md`, `DEVELOPMENT_LOG.md` — konteks dan progres.
- `.env.example` — nama variabel lingkungan (tanpa nilai asli).

## Langkah setup (milik klien)
1. Buat repository GitHub di akun drg. Gilang, unggah semua isi folder ini.
2. Buat project Supabase di akun drg. Gilang, lalu jalankan `0001_init.sql` di SQL Editor.
3. Login ke dashboard Supabase (Authentication) untuk membuat akun admin, lalu jalankan baris `insert into public.admin_users` di akhir file SQL dengan email admin.
4. Hubungkan repository ke Vercel (akun klien), set Root/Output Directory ke `public`.
5. Isi `public/config.js` dengan URL dan publishable key (Supabase → Settings → API). Jangan isi service_role key.
6. Buka `/admin/`, login dengan akun admin.

## Keamanan
Jangan commit `.env`, service role key, atau password database.
