create table public.vehicles (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid references public.profiles(id) on delete set null,
  name text not null,
  brand text not null,
  model_year int check (model_year between 1990 and 2100),
  type text not null check (type in ('sedan','suv','hatchback','van','pickup','luxury','electric')),
  seats int not null check (seats between 1 and 15),
  fuel text not null check (fuel in ('petrol','diesel','hybrid','electric')),
  transmission text not null check (transmission in ('manual','automatic')),
  price_per_day numeric(10,2) not null check (price_per_day > 0),
  description text,
  pickup_locations text[] not null default '{}',
  images text[] not null default '{}',
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index vehicles_type_idx on public.vehicles (type);
create index vehicles_price_idx on public.vehicles (price_per_day);
create index vehicles_seats_idx on public.vehicles (seats);
create index vehicles_fuel_idx on public.vehicles (fuel);
create index vehicles_transmission_idx on public.vehicles (transmission);
create index vehicles_active_idx on public.vehicles (is_active) where is_active = true;