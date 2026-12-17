-- ============================================================================
-- SCHEMA DATABASE: PENCATAT KESEHATAN HARIAN (CPMK 04 - PAKET 5)
-- Jalankan script ini di Supabase SQL Editor.
-- ============================================================================

-- 1. Tabel public.kesehatan
create table if not exists public.kesehatan (
  id bigint generated always as identity primary key,
  user_id uuid not null default auth.uid() references auth.users on delete cascade,
  tanggal date not null,
  berat_kg numeric(5,2) not null check (berat_kg >= 20 and berat_kg <= 300),
  tinggi_cm numeric(5,2) not null check (tinggi_cm >= 50 and tinggi_cm <= 250),
  sistolik int2 not null check (sistolik >= 70 and sistolik <= 250),
  diastolik int2 not null check (diastolik >= 40 and diastolik <= 150),
  jam_tidur numeric(3,1) not null check (jam_tidur >= 0 and jam_tidur <= 24),
  catatan text,
  -- Kolom terhitung otomatis (Generated Column) untuk BMI: berat(kg) / (tinggi(m))^2
  bmi numeric(5,2) generated always as (
    round((berat_kg / power(tinggi_cm / 100.0, 2))::numeric, 2)
  ) stored,
  created_at timestamptz not null default now(),

  -- Constraint tambahan sesuai aturan Paket 5
  constraint kesehatan_diastolik_lt_sistolik check (diastolik < sistolik),
  constraint kesehatan_user_tanggal_unique unique (user_id, tanggal)
);

-- Index untuk mempercepat query daftar per user urut tanggal terbaru
create index if not exists idx_kesehatan_user_tanggal
  on public.kesehatan (user_id, tanggal desc);

-- 2. Berikan hak akses tabel & sequence ke role API Supabase (tetap dijaga oleh RLS di bawah)
grant usage on schema public to anon, authenticated;
grant select, insert, update, delete on table public.kesehatan to anon, authenticated;
grant usage, select on all sequences in schema public to anon, authenticated;

-- 3. Aktifkan Row Level Security (RLS)
alter table public.kesehatan enable row level security;

-- 4. Policy RLS: pengguna hanya dapat mengakses & mengubah datanya sendiri
drop policy if exists "lihat milik sendiri" on public.kesehatan;
create policy "lihat milik sendiri"
  on public.kesehatan
  for select
  using (auth.uid() = user_id);

drop policy if exists "tambah milik sendiri" on public.kesehatan;
create policy "tambah milik sendiri"
  on public.kesehatan
  for insert
  with check (auth.uid() = user_id);

drop policy if exists "ubah milik sendiri" on public.kesehatan;
create policy "ubah milik sendiri"
  on public.kesehatan
  for update
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "hapus milik sendiri" on public.kesehatan;
create policy "hapus milik sendiri"
  on public.kesehatan
  for delete
  using (auth.uid() = user_id);
