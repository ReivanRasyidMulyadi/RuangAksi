-- Skema Database Supabase untuk RuangAksi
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

alter table public.profiles enable row level security;
alter table public.communities enable row level security;
alter table public.campaigns enable row level security;
alter table public.donations enable row level security;
alter table public.volunteer_registrations enable row level security;
alter table public.transparency_reports enable row level security;
