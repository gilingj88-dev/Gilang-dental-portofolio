-- Info singkat di bawah biografi (mis. Almamater, Pengalaman Klinis), bilingual. Sudah diterapkan (2026-12-18).
alter table public.profiles add column if not exists facts jsonb not null default '[]'::jsonb;
alter table public.profiles add constraint profiles_facts_is_array check (jsonb_typeof(facts) = 'array');
-- Isi awal:
-- update public.profiles set facts = '[{"label_id":"Almamater","label_en":"Alma Mater","value_id":"Universitas Jenderal Achmad Yani","value_en":"Universitas Jenderal Achmad Yani"},{"label_id":"Pengalaman Klinis","label_en":"Clinical Experience","value_id":"Fresh Graduate, Rumah Sakit & Puskesmas","value_en":"Fresh Graduate, Hospital & Community Health Center"}]'::jsonb where id = 1;
