-- ============================================================================
-- SafarNama PK - Phase 3: Supabase Database Schema, Triggers, Realtime & RLS
-- Supports both Web and Flutter (Android/iOS) clients with Guest Browsing
-- and strict server-enforced Admin / Owner Row-Level Security.
-- ============================================================================

create extension if not exists "pgcrypto";

-- 1. PROFILES (Linked 1:1 with auth.users)
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '',
  phone text not null default '',
  cnic text not null default '',
  city text not null default 'Islamabad',
  role text not null default 'traveler' check (role in ('traveler', 'admin')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Auto-create profile row on Supabase Auth signup
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, full_name, phone, role)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'full_name', split_part(new.email, '@', 1)),
    coalesce(new.raw_user_meta_data ->> 'phone', ''),
    'traveler'
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

-- Admin role helper (prevents recursive RLS lookups)
create or replace function public.is_admin()
returns boolean
language sql
security definer
stable
set search_path = public
as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and role = 'admin'
  );
$$;

-- 2. DESTINATIONS
create table if not exists public.destinations (
  id text primary key,
  name text not null,
  slug text unique not null,
  region text not null,
  tagline text not null default '',
  badge text not null default '',
  category text not null default 'Mountains & Valleys',
  lat double precision not null,
  lng double precision not null,
  altitude text not null default '',
  best_season text not null default '',
  temperature text not null default '',
  road_status text not null default '',
  cover_image text not null default '',
  highlights text[] not null default '{}',
  average_tour_price integer not null default 0,
  rating numeric(3,2) not null default 4.85,
  featured boolean not null default false,
  created_at timestamptz not null default now()
);

-- 3. TOURS
create table if not exists public.tours (
  id text primary key,
  destination_id text references public.destinations(id) on delete set null,
  title text not null,
  destination_name text not null default '',
  region text not null default '',
  badge text not null default '',
  category text not null default 'Guided Expedition',
  price_pkr integer not null check (price_pkr >= 0),
  original_price_pkr integer,
  days integer not null check (days > 0),
  nights integer not null default 0,
  difficulty text not null default 'Easy to Moderate',
  transport_type text not null default '',
  hotel_category text not null default '',
  description text not null default '',
  itinerary jsonb not null default '[]'::jsonb,
  inclusions text[] not null default '{}',
  images text[] not null default '{}',
  available_seats integer not null default 12,
  rating numeric(3,2) not null default 4.90,
  reviews_count integer not null default 0,
  created_at timestamptz not null default now()
);

-- 4. HOTELS / STAYS
create table if not exists public.hotels (
  id text primary key,
  destination_id text references public.destinations(id) on delete set null,
  name text not null,
  destination_name text not null default '',
  type text not null default 'Mountain Resort',
  price_per_night integer not null check (price_per_night >= 0),
  amenities text[] not null default '{}',
  room_types text[] not null default '{}',
  image_url text not null default '',
  lat double precision not null,
  lng double precision not null,
  rating numeric(3,2) not null default 4.90,
  reviews_count integer not null default 0,
  available_rooms integer not null default 5,
  featured boolean not null default false,
  created_at timestamptz not null default now()
);

-- 5. VEHICLES (4x4 Fleet & Chauffeured Rentals)
create table if not exists public.vehicles (
  id text primary key,
  destination_id text references public.destinations(id) on delete set null,
  name text not null,
  type text not null,
  capacity text not null,
  driver_name text not null default 'Licensed Mountain Chauffeur',
  driver_included boolean not null default true,
  price_per_day integer not null check (price_per_day >= 0),
  terrain_suitability text not null default '',
  features text[] not null default '{}',
  image_url text not null default '',
  rating numeric(3,2) not null default 4.90,
  trips_completed integer not null default 100,
  created_at timestamptz not null default now()
);

-- 6. ROAD STATUS (Live NHMP & Northern Pass Advisories)
create table if not exists public.road_status (
  id text primary key,
  road_name text not null,
  section text not null default '',
  status text not null check (status in ('open', 'restricted', 'closed')),
  status_label text not null default 'OPEN',
  weather text not null default 'Clear',
  temperature text not null default '15°C',
  suitable_vehicles text not null default 'All vehicles',
  note text not null default '',
  lat double precision not null default 35.9208,
  lng double precision not null default 74.3080,
  updated_at timestamptz not null default now()
);

-- 7. BOOKINGS
create table if not exists public.bookings (
  id text primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  item_type text not null check (item_type in ('tour', 'hotel', 'transport')),
  item_id text not null,
  item_title text not null,
  start_date date not null,
  end_date date not null,
  guests integer not null default 1 check (guests > 0),
  traveler_name text not null,
  traveler_phone text not null,
  traveler_email text not null default '',
  traveler_cnic text not null default '',
  notes text not null default '',
  total_pkr integer not null check (total_pkr >= 0),
  payment_method text not null default 'jazzcash',
  status text not null default 'pending' check (status in ('pending', 'confirmed', 'cancelled')),
  created_at timestamptz not null default now()
);

-- 8. PAYMENTS
create table if not exists public.payments (
  id uuid primary key default gen_random_uuid(),
  booking_id text not null references public.bookings(id) on delete cascade,
  method text not null check (method in ('jazzcash', 'easypaisa', 'raast', 'cash_on_arrival')),
  status text not null default 'pending' check (status in ('pending', 'paid', 'failed')),
  reference text not null default '',
  created_at timestamptz not null default now()
);

-- ============================================================================
-- ROW LEVEL SECURITY (Enabled on EVERY table)
-- ============================================================================

alter table public.profiles enable row level security;
alter table public.destinations enable row level security;
alter table public.tours enable row level security;
alter table public.hotels enable row level security;
alter table public.vehicles enable row level security;
alter table public.road_status enable row level security;
alter table public.bookings enable row level security;
alter table public.payments enable row level security;

-- PROFILES: Users read/update own profile; cannot self-promote to admin
drop policy if exists "Users can view own profile or admin can view all" on public.profiles;
create policy "Users can view own profile or admin can view all"
  on public.profiles for select
  using (auth.uid() = id or public.is_admin());

drop policy if exists "Users can insert own traveler profile" on public.profiles;
create policy "Users can insert own traveler profile"
  on public.profiles for insert
  with check (auth.uid() = id and role = 'traveler');

drop policy if exists "Users can update own profile without changing role" on public.profiles;
create policy "Users can update own profile without changing role"
  on public.profiles for update
  using (auth.uid() = id or public.is_admin())
  with check (
    (auth.uid() = id and role = (select p.role from public.profiles p where p.id = auth.uid()))
    or public.is_admin()
  );

-- CATALOGUE TABLES: Public read (supports guest browsing), Admin-only write
drop policy if exists "Public read destinations" on public.destinations;
create policy "Public read destinations"
  on public.destinations for select to anon, authenticated using (true);
drop policy if exists "Admin write destinations" on public.destinations;
create policy "Admin write destinations"
  on public.destinations for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

drop policy if exists "Public read tours" on public.tours;
create policy "Public read tours"
  on public.tours for select to anon, authenticated using (true);
drop policy if exists "Admin write tours" on public.tours;
create policy "Admin write tours"
  on public.tours for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

drop policy if exists "Public read hotels" on public.hotels;
create policy "Public read hotels"
  on public.hotels for select to anon, authenticated using (true);
drop policy if exists "Admin write hotels" on public.hotels;
create policy "Admin write hotels"
  on public.hotels for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

drop policy if exists "Public read vehicles" on public.vehicles;
create policy "Public read vehicles"
  on public.vehicles for select to anon, authenticated using (true);
drop policy if exists "Admin write vehicles" on public.vehicles;
create policy "Admin write vehicles"
  on public.vehicles for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

drop policy if exists "Public read road_status" on public.road_status;
create policy "Public read road_status"
  on public.road_status for select to anon, authenticated using (true);
drop policy if exists "Admin write road_status" on public.road_status;
create policy "Admin write road_status"
  on public.road_status for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

-- BOOKINGS: Users read/create/cancel only their own bookings; Admin can manage all
drop policy if exists "Users read own bookings" on public.bookings;
create policy "Users read own bookings"
  on public.bookings for select to authenticated
  using (auth.uid() = user_id or public.is_admin());

drop policy if exists "Users create own bookings" on public.bookings;
create policy "Users create own bookings"
  on public.bookings for insert to authenticated
  with check (auth.uid() = user_id);

drop policy if exists "Users update own bookings" on public.bookings;
create policy "Users update own bookings"
  on public.bookings for update to authenticated
  using (auth.uid() = user_id or public.is_admin())
  with check (auth.uid() = user_id or public.is_admin());

-- PAYMENTS: Users read/create payments for their own bookings; server Edge Function verifies paid status
drop policy if exists "Users read own payments" on public.payments;
create policy "Users read own payments"
  on public.payments for select to authenticated
  using (
    exists (
      select 1 from public.bookings b
      where b.id = payments.booking_id and b.user_id = auth.uid()
    )
    or public.is_admin()
  );

drop policy if exists "Users insert own pending payments" on public.payments;
create policy "Users insert own pending payments"
  on public.payments for insert to authenticated
  with check (
    status = 'pending'
    and exists (
      select 1 from public.bookings b
      where b.id = payments.booking_id and b.user_id = auth.uid()
    )
  );

-- Enable Realtime on road_status for live highway alerts
do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime' and tablename = 'road_status'
  ) then
    alter publication supabase_realtime add table public.road_status;
  end if;
end $$;
