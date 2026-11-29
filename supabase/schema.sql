-- Skema Database, RLS Policies & Storage Buckets untuk RuangAksi
-- Jalankan SQL ini di Supabase Dashboard -> SQL Editor

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null,
  email text not null,
  whatsapp text,
  domicile text,
  bio text,
  role text not null default 'user',
  created_at timestamptz not null default now()
);

create table if not exists public.communities (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid references public.profiles(id) on delete set null,
  name text not null,
  category text not null,
  description text,
  whatsapp_admin text,
  address text,
  bank_name text,
  bank_account text,
  bank_owner text,
  status text not null default 'pending',
  created_at timestamptz not null default now()
);

create table if not exists public.campaigns (
  id uuid primary key default gen_random_uuid(),
  community_id uuid references public.communities(id) on delete cascade,
  type text not null, -- 'donation' | 'volunteer'
  title text not null,
  sdg_tags text[] default '{}',
  target_amount bigint default 0,
  collected_amount bigint default 0,
  target_volunteers int default 0,
  location text,
  event_date text,
  description text,
  status text not null default 'pending',
  created_at timestamptz not null default now()
);

create table if not exists public.donations (
  id uuid primary key default gen_random_uuid(),
  campaign_id uuid references public.campaigns(id) on delete cascade,
  donor_id uuid references public.profiles(id) on delete set null,
  donation_type text not null, -- 'money' | 'goods'
  amount bigint default 0,
  delivery_method text,
  items_summary text,
  proof_url text,
  is_anonymous boolean default false,
  status text not null default 'pending',
  created_at timestamptz not null default now()
);

create table if not exists public.volunteer_registrations (
  id uuid primary key default gen_random_uuid(),
  campaign_id uuid references public.campaigns(id) on delete cascade,
  user_id uuid references public.profiles(id) on delete cascade,
  division text not null,
  whatsapp text not null,
  motivation text,
  status text not null default 'pending',
  created_at timestamptz not null default now()
);

create table if not exists public.transparency_reports (
  id uuid primary key default gen_random_uuid(),
  campaign_id uuid references public.campaigns(id) on delete cascade,
  title text not null,
  summary text not null,
  report_date text,
  created_at timestamptz not null default now()
);

-- Enable RLS
alter table public.profiles enable row level security;
alter table public.communities enable row level security;
alter table public.campaigns enable row level security;
alter table public.donations enable row level security;
alter table public.volunteer_registrations enable row level security;
alter table public.transparency_reports enable row level security;

-- RLS Policies: Profiles
drop policy if exists "Users can view own profile" on public.profiles;
create policy "Users can view own profile" on public.profiles
  for select using (auth.uid() = id);
drop policy if exists "Users can insert own profile" on public.profiles;
create policy "Users can insert own profile" on public.profiles
  for insert with check (auth.uid() = id);
drop policy if exists "Users can update own profile" on public.profiles;
create policy "Users can update own profile" on public.profiles
  for update using (auth.uid() = id);

-- RLS Policies: Communities
drop policy if exists "Public can view verified communities" on public.communities;
create policy "Public can view verified communities" on public.communities
  for select using (status = 'verified' or auth.uid() = owner_id);
drop policy if exists "Authenticated users can register community" on public.communities;
create policy "Authenticated users can register community" on public.communities
  for insert with check (auth.uid() = owner_id);
drop policy if exists "Owner can update own community" on public.communities;
create policy "Owner can update own community" on public.communities
  for update using (auth.uid() = owner_id);

-- RLS Policies: Campaigns & Reports
drop policy if exists "Public can view active campaigns" on public.campaigns;
create policy "Public can view active campaigns" on public.campaigns
  for select using (status = 'active' or auth.role() = 'authenticated');
drop policy if exists "Authenticated can create campaigns" on public.campaigns;
create policy "Authenticated can create campaigns" on public.campaigns
  for insert with check (auth.role() = 'authenticated');
drop policy if exists "Public can view transparency reports" on public.transparency_reports;
create policy "Public can view transparency reports" on public.transparency_reports
  for select using (true);
drop policy if exists "Authenticated can publish reports" on public.transparency_reports;
create policy "Authenticated can publish reports" on public.transparency_reports
  for insert with check (auth.role() = 'authenticated');

-- RLS Policies: Donations & Volunteer Registrations
drop policy if exists "Users can view own donations" on public.donations;
create policy "Users can view own donations" on public.donations
  for select using (auth.uid() = donor_id);
drop policy if exists "Users can submit donations" on public.donations;
create policy "Users can submit donations" on public.donations
  for insert with check (auth.uid() = donor_id);
drop policy if exists "Users can view own registrations" on public.volunteer_registrations;
create policy "Users can view own registrations" on public.volunteer_registrations
  for select using (auth.uid() = user_id);
drop policy if exists "Users can register as volunteer" on public.volunteer_registrations;
create policy "Users can register as volunteer" on public.volunteer_registrations
  for insert with check (auth.uid() = user_id);

-- Storage Buckets
insert into storage.buckets (id, name, public)
values
  ('campaign-banners', 'campaign-banners', true),
  ('payment-proofs', 'payment-proofs', false),
  ('kyc-documents', 'kyc-documents', false),
  ('transparency-reports', 'transparency-reports', true)
on conflict (id) do nothing;

drop policy if exists "Authenticated users can upload proofs" on storage.objects;
create policy "Authenticated users can upload proofs" on storage.objects
  for insert with check (auth.role() = 'authenticated');
drop policy if exists "Public can read public buckets" on storage.objects;
create policy "Public can read public buckets" on storage.objects
  for select using (bucket_id in ('campaign-banners', 'transparency-reports'));

-- Seed Data Awal (Opsional, aman dijalankan berulang)
insert into public.campaigns (id, type, title, sdg_tags, target_amount, collected_amount, target_volunteers, location, event_date, description, status)
values
  (
    '11111111-1111-1111-1111-111111111111',
    'donation',
    'Bantu Paket Sembako Keluarga Prasejahtera Pesisir',
    array['SDG 1'],
    10000000,
    3500000,
    0,
    'Muara Gembong, Bekasi',
    '14 Hari Lagi',
    'Masyarakat nelayan pesisir Muara Gembong menghadapi masa paceklik akibat gelombang pasang tinggi.',
    'active'
  ),
  (
    '22222222-2222-2222-2222-222222222222',
    'volunteer',
    'Aksi Tanam 1.000 Mangrove & Bersih Pantai Muara',
    array['SDG 13', 'SDG 15'],
    0,
    0,
    30,
    'Hutan Mangrove Ecomarine, Jakarta Utara',
    'Sabtu, 28 Mar 2026 • 07:30 WIB',
    'Penanaman 1.000 bibit mangrove Rhizophora mucronata bersama relawan.',
    'active'
  )
on conflict (id) do nothing;
