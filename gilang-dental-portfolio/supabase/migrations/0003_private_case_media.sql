-- Foto kasus disimpan di bucket private-media. Pengunjung hanya bisa membaca (dan membuat signed URL untuk)
-- media milik kasus published + publish_confirmed. Sudah diterapkan pada project klien (2026-12-17).
create or replace function public.is_published_media(p_bucket text, p_path text) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.media_assets m
    where m.bucket = p_bucket and m.path = p_path and m.deleted_at is null and (
      exists (select 1 from public.case_media cm join public.clinical_cases c on c.id = cm.case_id
              where cm.media_id = m.id and c.status = 'published' and c.publish_confirmed and c.deleted_at is null)
      or exists (select 1 from public.clinical_cases c
              where c.cover_media_id = m.id and c.status = 'published' and c.publish_confirmed and c.deleted_at is null)
    )
  );
$$;
revoke execute on function public.is_published_media(text, text) from public;
grant execute on function public.is_published_media(text, text) to anon, authenticated;

drop policy "public read" on public.media_assets;
create policy "public read" on public.media_assets for select to anon, authenticated
using (
  deleted_at is null and (
    public.is_published_media(bucket, path)
    or (bucket = 'public-media' and exists (select 1 from public.profiles p where p.photo_path = media_assets.path))
  )
);

create policy "public read published private media" on storage.objects for select to anon, authenticated
using (bucket_id = 'private-media' and public.is_published_media(bucket_id, name));
