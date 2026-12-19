-- Statistik di panel admin: pemakaian penyimpanan dan jumlah pengunjung. Diterapkan 2026-12-19.
-- Pengunjung dihitung per browser per hari (id acak di localStorage, tanpa IP atau data pribadi).
create table if not exists public.site_visits (
  visitor uuid not null,
  day date not null default ((now() at time zone 'Asia/Jakarta')::date),
  primary key (visitor, day)
);
alter table public.site_visits enable row level security;
-- Tanpa policy: tabel hanya bisa diakses lewat fungsi di bawah.

create or replace function public.track_visit(v uuid)
returns void language plpgsql security definer set search_path = '' as $$
begin
  if v is null then return; end if;
  insert into public.site_visits(visitor, day)
  values (v, (now() at time zone 'Asia/Jakarta')::date)
  on conflict do nothing;
end $$;
revoke all on function public.track_visit(uuid) from public;
grant execute on function public.track_visit(uuid) to anon, authenticated;

create or replace function public.admin_stats()
returns json language plpgsql security definer set search_path = '' as $$
declare
  today date := (now() at time zone 'Asia/Jakarta')::date;
  r json;
begin
  if not public.is_admin() then raise exception 'Akses ditolak'; end if;
  select json_build_object(
    'storage_bytes', (select coalesce(sum((metadata->>'size')::bigint),0) from storage.objects),
    'storage_files', (select count(*) from storage.objects),
    'db_bytes', pg_database_size(current_database()),
    'today', (select count(*) from public.site_visits where day = today),
    'week', (select count(distinct visitor) from public.site_visits where day > today - 7),
    'month', (select count(distinct visitor) from public.site_visits where day > today - 30),
    'total', (select count(distinct visitor) from public.site_visits),
    'since', (select min(day) from public.site_visits)
  ) into r;
  return r;
end $$;
revoke all on function public.admin_stats() from public, anon;
grant execute on function public.admin_stats() to authenticated;
