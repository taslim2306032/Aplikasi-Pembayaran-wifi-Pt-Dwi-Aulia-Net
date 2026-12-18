-- Referensi skema & RLS (DRAFT untuk presentasi/demo)
-- Project: Aplikasi Pembayaran WiFi PT Dwi Aulia Net
-- Catatan: sesuaikan dengan schema aktual di Supabase project Anda.

-- =========================
-- TABEL
-- =========================
create table if not exists public.users (
  id bigint generated always as identity primary key,
  username text unique not null,
  password text not null, -- hash (sha256) untuk prototipe
  name text not null,
  phone text not null,
  address text not null,
  role text not null check (role in ('admin', 'pelanggan')),
  customer_number text,
  package_id bigint references public.packages(id)
);

create table if not exists public.packages (
  id bigint generated always as identity primary key,
  name text not null,
  speed text not null,
  price numeric not null
);

create table if not exists public.bills (
  id bigint generated always as identity primary key,
  user_id bigint not null references public.users(id) on delete cascade,
  month text not null,
  amount numeric not null,
  due_date text not null,
  status text not null default 'unpaid', -- unpaid | pending | paid
  payment_method text,
  payment_date text,
  receipt_url text,
  admin_notes text
);

create table if not exists public.payment_methods (
  id bigint generated always as identity primary key,
  category text not null,
  name text not null,
  account_number text not null,
  account_name text not null
);

create table if not exists public.complaints (
  id bigint generated always as identity primary key,
  user_id bigint not null references public.users(id) on delete cascade,
  subject text not null,
  message text not null,
  status text not null default 'open',
  created_at timestamptz default now()
);

create table if not exists public.app_settings (
  id bigint generated always as identity primary key,
  min_version text,
  download_url text
);

-- Storage bucket untuk bukti pembayaran
-- insert into storage.buckets (id, name, public) values ('payment-proofs', 'payment-proofs', true);

-- =========================
-- RLS (CONTOH / DRAFT)
-- =========================
-- Aktifkan RLS
alter table public.users enable row level security;
alter table public.packages enable row level security;
alter table public.bills enable row level security;
alter table public.payment_methods enable row level security;
alter table public.complaints enable row level security;
alter table public.app_settings enable row level security;

-- CATATAN PENTING (kondisi demo saat ini):
-- Aplikasi ini memakai tabel `users` custom (bukan Supabase Auth) dan anon key di client.
-- Untuk demo, kebijakan dapat dibuat longgar; untuk produksi WAJIB migrasi ke Supabase Auth
-- dan kebijakan berbasis auth.uid() / role claim.

-- Contoh kebijakan DEMO (longgar, jangan dipakai produksi apa adanya):
-- Packages & payment methods boleh dibaca publik (untuk tampilan pelanggan)
create policy "demo_read_packages" on public.packages for select using (true);
create policy "demo_read_payment_methods" on public.payment_methods for select using (true);
create policy "demo_read_app_settings" on public.app_settings for select using (true);

-- Contoh pola PRODUKSI (jika pakai Supabase Auth + kolom auth_user_id di users):
-- create policy "users_read_own" on public.users
--   for select using (auth.uid() = auth_user_id);
-- create policy "bills_read_own" on public.bills
--   for select using (
--     exists (select 1 from public.users u where u.id = bills.user_id and u.auth_user_id = auth.uid())
--   );
-- create policy "bills_insert_own_receipt_flow" on public.bills
--   for update using (
--     exists (select 1 from public.users u where u.id = bills.user_id and u.auth_user_id = auth.uid())
--   );
-- create policy "admin_all" on public.bills
--   for all using (
--     exists (select 1 from public.users u where u.auth_user_id = auth.uid() and u.role = 'admin')
--   );

-- Storage policy contoh (produksi, jika pakai auth):
-- create policy "public read payment proofs" on storage.objects for select using (bucket_id = 'payment-proofs');
-- create policy "auth upload payment proofs" on storage.objects for insert with check (bucket_id = 'payment-proofs' and auth.role() = 'authenticated');
