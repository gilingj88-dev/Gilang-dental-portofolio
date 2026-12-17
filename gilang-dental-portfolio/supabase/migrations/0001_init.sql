-- Dental Portfolio: drg. Gilang Juliansyah Saputra
-- Sudah diterapkan pada project Supabase milik klien (ref ijccdxqsajzzqnfqxwqx).
-- Jalankan hanya pada project milik klien ini.

create or replace function public.set_updated_at() returns trigger language plpgsql set search_path = '' as $$
begin new.updated_at = now(); return new; end $$;

create table public.admin_users (
  user_id uuid primary key references auth.users(id) on delete cascade,
  email text,
  created_at timestamptz not null default now()
);

create or replace function public.is_admin() returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.admin_users where user_id = auth.uid());
$$;

create table public.site_settings (
  key text primary key, value jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

create table public.profiles (
  id int primary key default 1 check (id = 1),
  name text not null, title_id text, title_en text,
  bio_id text, bio_en text, location text, photo_path text,
  email text, whatsapp text, instagram text, linkedin text,
  cta_id text, cta_en text, updated_at timestamptz not null default now()
);

create table public.dental_categories (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique,
  name_id text not null, name_en text not null,
  description_id text, description_en text, icon text,
  sort_order int not null default 0, is_visible boolean not null default true,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);

create table public.media_assets (
  id uuid primary key default gen_random_uuid(),
  bucket text not null check (bucket in ('public-media','private-media')),
  path text not null unique,
  kind text not null check (kind in ('image','pdf')),
  mime_type text, size_bytes bigint check (size_bytes >= 0), width int, height int,
  alt_id text, alt_en text,
  created_at timestamptz not null default now(), deleted_at timestamptz
);

create table public.clinical_cases (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique,
  title_id text not null, title_en text,
  category_id uuid references public.dental_categories(id) on delete set null,
  treatment_type text, tooth_number text,
  short_desc_id text, short_desc_en text, full_desc_id text, full_desc_en text,
  clinical_considerations text, treatment_objective text, treatment_outcome text,
  case_date date, cover_media_id uuid references public.media_assets(id) on delete set null,
  is_featured boolean not null default false, feature_order int,
  display_order int not null default 0,
  status text not null default 'draft' check (status in ('draft','published','archived','trash')),
  publish_confirmed boolean not null default false,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
  deleted_at timestamptz
);
create index on public.clinical_cases (status, display_order);
create index on public.clinical_cases (category_id);
create index on public.clinical_cases (cover_media_id);

create table public.case_media (
  id uuid primary key default gen_random_uuid(),
  case_id uuid not null references public.clinical_cases(id) on delete cascade,
  media_id uuid not null references public.media_assets(id) on delete restrict,
  role text not null check (role in ('cover','gallery','before','after')),
  caption_id text, caption_en text, sort_order int not null default 0
);
create index on public.case_media (case_id, sort_order);
create index on public.case_media (media_id);

create table public.cv_sections (
  id uuid primary key default gen_random_uuid(),
  title_id text not null, title_en text not null,
  sort_order int not null default 0, is_visible boolean not null default true
);
create table public.cv_entries (
  id uuid primary key default gen_random_uuid(),
  section_id uuid not null references public.cv_sections(id) on delete cascade,
  title_id text, title_en text, meta_id text, meta_en text, body_id text, body_en text,
  bullets_id jsonb not null default '[]', bullets_en jsonb not null default '[]',
  sort_order int not null default 0
);
create index on public.cv_entries (section_id, sort_order);

create table public.activity_logs (
  id bigserial primary key, admin_id uuid, action text not null,
  entity text, entity_id text, created_at timestamptz not null default now()
);

create trigger t_upd before update on public.profiles for each row execute function public.set_updated_at();
create trigger t_upd before update on public.dental_categories for each row execute function public.set_updated_at();
create trigger t_upd before update on public.clinical_cases for each row execute function public.set_updated_at();
create trigger t_upd before update on public.site_settings for each row execute function public.set_updated_at();

-- Row Level Security
alter table public.admin_users enable row level security;
alter table public.site_settings enable row level security;
alter table public.profiles enable row level security;
alter table public.dental_categories enable row level security;
alter table public.media_assets enable row level security;
alter table public.clinical_cases enable row level security;
alter table public.case_media enable row level security;
alter table public.cv_sections enable row level security;
alter table public.cv_entries enable row level security;
alter table public.activity_logs enable row level security;

do $$ declare t text; begin
  foreach t in array array['site_settings','profiles','dental_categories','media_assets','clinical_cases','case_media','cv_sections','cv_entries'] loop
    execute format('create policy "admin all" on public.%I for all to authenticated using (public.is_admin()) with check (public.is_admin())', t);
  end loop; end $$;
create policy "admin read self" on public.admin_users for select to authenticated using (user_id = auth.uid());
create policy "admin logs" on public.activity_logs for all to authenticated using (public.is_admin()) with check (public.is_admin());

create policy "public read" on public.site_settings for select to anon, authenticated using (true);
create policy "public read" on public.profiles for select to anon, authenticated using (true);
create policy "public read" on public.dental_categories for select to anon, authenticated using (is_visible);
create policy "public read" on public.clinical_cases for select to anon, authenticated
  using (status = 'published' and publish_confirmed and deleted_at is null);
create policy "public read" on public.case_media for select to anon, authenticated
  using (exists (select 1 from public.clinical_cases c where c.id = case_id and c.status = 'published' and c.publish_confirmed and c.deleted_at is null));
create policy "public read" on public.media_assets for select to anon, authenticated
  using (bucket = 'public-media' and deleted_at is null);
create policy "public read" on public.cv_sections for select to anon, authenticated using (is_visible);
create policy "public read" on public.cv_entries for select to anon, authenticated
  using (exists (select 1 from public.cv_sections s where s.id = section_id and s.is_visible));

-- Storage
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types) values
 ('public-media','public-media',true,10485760,array['image/jpeg','image/png','image/webp','application/pdf']),
 ('private-media','private-media',false,10485760,array['image/jpeg','image/png','image/webp','application/pdf'])
on conflict (id) do nothing;
create policy "admin storage write" on storage.objects for all to authenticated
  using (bucket_id in ('public-media','private-media') and public.is_admin())
  with check (bucket_id in ('public-media','private-media') and public.is_admin());
-- Bucket publik dilayani lewat URL publik; tidak perlu policy SELECT (mencegah pencantuman isi bucket).

-- Batasi eksekusi fungsi
revoke execute on function public.is_admin() from public, anon;
grant execute on function public.is_admin() to authenticated;

-- Data awal
insert into public.profiles (name,title_id,title_en,location,email,whatsapp)
values ('drg. Gilang Juliansyah Saputra','Dokter Gigi','Dentist','Sukabumi, Jawa Barat','Gilangjulian211@gmail.com','082318192096');
insert into public.dental_categories (slug,name_id,name_en,sort_order) values
 ('restorative','Restorative Dentistry','Restorative Dentistry',1),
 ('oral-surgery','Bedah Mulut dan Ekstraksi','Oral Surgery and Extraction',2),
 ('periodontics','Periodontics','Periodontics',3),
 ('prosthodontics','Prosthodontics','Prosthodontics',4),
 ('endodontics','Endodontics','Endodontics',5),
 ('orthodontics','Orthodontics','Orthodontics',6),
 ('pediatric','Pediatric Dentistry','Pediatric Dentistry',7),
 ('preventive','Preventive Dentistry','Preventive Dentistry',8),
 ('aesthetic','Aesthetic Dentistry','Aesthetic Dentistry',9),
 ('oral-medicine','Oral Medicine','Oral Medicine',10),
 ('other','Kasus Klinis Lainnya','Other Clinical Cases',11);

-- SETELAH akun admin dibuat di Authentication, daftarkan sebagai admin (ganti email):
-- insert into public.admin_users (user_id,email) select id,email from auth.users where email = 'EMAIL_ADMIN';
