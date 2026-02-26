-- Supabase / PostgreSQL schema for AeroRoad

-- Table profiles
create table if not exists profiles (
  id uuid primary key default gen_random_uuid(),
  username text,
  email text not null unique,
  created_at timestamptz default now()
);

-- Table history
create table if not exists history (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references profiles(id),
  label text,
  lat_a double precision,
  lng_a double precision,
  lat_b double precision,
  lng_b double precision,
  dist_linear double precision,
  dist_road double precision,
  created_at timestamptz default now()
);

-- Table shares
create table if not exists shares (
  id uuid primary key default gen_random_uuid(),
  sender_id uuid references profiles(id),
  receiver_email text,
  distance_data_json jsonb,
  shared_at timestamptz default now()
);
