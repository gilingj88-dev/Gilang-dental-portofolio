-- Pengunjung hanya bisa membaca metadata media yang dipakai kasus published+dikonfirmasi, atau foto profil.
-- Sudah diterapkan pada project Supabase klien (2026-12-17).
drop policy "public read" on public.media_assets;
create policy "public read" on public.media_assets for select to anon, authenticated
using (
  bucket = 'public-media' and deleted_at is null and (
    exists (select 1 from public.case_media cm join public.clinical_cases c on c.id = cm.case_id
            where cm.media_id = media_assets.id and c.status = 'published' and c.publish_confirmed and c.deleted_at is null)
    or exists (select 1 from public.clinical_cases c
            where c.cover_media_id = media_assets.id and c.status = 'published' and c.publish_confirmed and c.deleted_at is null)
    or exists (select 1 from public.profiles p where p.photo_path = media_assets.path)
  )
);
