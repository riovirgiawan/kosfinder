-- ==============================================================================
-- Migrasi Awal Skema Database KosFinder (Versi 1)
-- Target: Supabase / PostgreSQL
-- File: supabase/migrations/001_init.sql
-- ==============================================================================

-- 1. Buat Tabel Kos
create table if not exists public.kos (
    id uuid primary key default gen_random_uuid(),
    owner_id uuid not null references auth.users(id) on delete cascade,
    name text not null,
    description text,
    price_per_month numeric(12, 2) not null check (price_per_month >= 0),
    location text not null,
    facilities text not null,
    created_at timestamp with time zone default now() not null,
    updated_at timestamp with time zone default now() not null
);

-- 2. Komentar Tabel & Kolom
comment on table public.kos is 'Tabel utama penyimpan data informasi kos';
comment on column public.kos.id is 'Pengenal unik entitas kos (UUID)';
comment on column public.kos.owner_id is 'ID pemilik kos yang terikat dengan auth.users';
comment on column public.kos.price_per_month is 'Harga sewa per bulan bertipe numerik';

-- 3. Indeks Performa
create index if not exists idx_kos_owner_id on public.kos(owner_id);
create index if not exists idx_kos_price_per_month on public.kos(price_per_month);
create index if not exists idx_kos_created_at on public.kos(created_at desc);

-- 4. Fungsi & Trigger Otomatis untuk Kolom updated_at
create or replace function public.handle_updated_at()
returns trigger as $$
begin
    new.updated_at = now();
    return new;
end;
$$ language plpgsql;

drop trigger if exists trigger_set_updated_at on public.kos;
create trigger trigger_set_updated_at
before update on public.kos
for each row
execute function public.handle_updated_at();

-- 5. Aktifkan Row Level Security (RLS)
alter table public.kos enable row level security;

-- 6. Hak Akses Tabel (Table Grants)
grant select on table public.kos to anon, authenticated;
grant insert, update, delete on table public.kos to authenticated;

-- 7. Kebijakan Keamanan (Row Level Security Policies)

-- A. SELECT: Publik (anon dan authenticated) dapat membaca semua data kos
create policy "Allow public read access for all users"
on public.kos
for select
to anon, authenticated
using (true);

-- B. INSERT: Hanya pengguna terautentikasi yang dapat menambahkan data kos milik sendiri
create policy "Allow authenticated owners to insert their own kos"
on public.kos
for insert
to authenticated
with check (auth.uid() = owner_id);

-- C. UPDATE: Hanya pemilik data yang dapat memperbarui kos miliknya sendiri
create policy "Allow owners to update their own kos"
on public.kos
for update
to authenticated
using (auth.uid() = owner_id)
with check (auth.uid() = owner_id);

-- D. DELETE: Hanya pemilik data yang dapat menghapus (hard delete) kos miliknya sendiri
create policy "Allow owners to delete their own kos"
on public.kos
for delete
to authenticated
using (auth.uid() = owner_id);
