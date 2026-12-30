-- Brewgoblin schema and row-level security.
-- Run this in the Supabase SQL editor after you create a project.
-- Column names use snake_case, which is the Postgres default.

create extension if not exists "pgcrypto";

-- User: id, username, avatar
create table if not exists public.users (
  id uuid primary key references auth.users (id) on delete cascade,
  username text not null,
  avatar text
);

-- Cafe: id, name, address, lat, lng, MapKit place identifier
create table if not exists public.cafes (
  id uuid primary key default gen_random_uuid(),
  place_identifier text unique,
  name text not null,
  address text,
  lat double precision not null,
  lng double precision not null
);

-- Review: id, userId, cafeId, drink, isIced, beanCountry, rating, flavorTags, photo, note, createdAt
create table if not exists public.reviews (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.users (id) on delete cascade,
  cafe_id uuid not null references public.cafes (id) on delete cascade,
  drink text not null,
  is_iced boolean not null default false,
  bean_country text,
  rating integer not null check (rating between 1 and 5),
  flavor_tags text[] not null default '{}',
  photo text,
  note text,
  created_at timestamptz not null default now()
);

-- Loot: id, name, rule, target
create table if not exists public.loot (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  rule text not null,
  target integer not null check (target > 0)
);

-- UserLoot: userId, lootId, progress, earnedAt
create table if not exists public.user_loot (
  user_id uuid not null references public.users (id) on delete cascade,
  loot_id uuid not null references public.loot (id) on delete cascade,
  progress integer not null default 0 check (progress >= 0),
  earned_at timestamptz,
  primary key (user_id, loot_id)
);

create index if not exists reviews_user_id_idx on public.reviews (user_id);
create index if not exists reviews_cafe_id_idx on public.reviews (cafe_id);
create index if not exists user_loot_user_id_idx on public.user_loot (user_id);

-- New Apple sign-in creates a profile row.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.users (id, username, avatar)
  values (
    new.id,
    coalesce(
      nullif(new.raw_user_meta_data->>'full_name', ''),
      split_part(coalesce(new.email, 'goblin'), '@', 1),
      'Goblin'
    ),
    null
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

alter table public.users enable row level security;
alter table public.cafes enable row level security;
alter table public.reviews enable row level security;
alter table public.loot enable row level security;
alter table public.user_loot enable row level security;

-- Users: signed-in people can read profiles. A user edits only their own row.
drop policy if exists "Signed-in users can read users" on public.users;
create policy "Signed-in users can read users"
  on public.users for select
  to authenticated
  using (true);

drop policy if exists "Users can insert their own profile" on public.users;
create policy "Users can insert their own profile"
  on public.users for insert
  to authenticated
  with check (auth.uid() = id);

drop policy if exists "Users can update their own profile" on public.users;
create policy "Users can update their own profile"
  on public.users for update
  to authenticated
  using (auth.uid() = id)
  with check (auth.uid() = id);

-- Cafes: signed-in users can read. Signed-in users can add a café so a later review can point at it.
drop policy if exists "Signed-in users can read cafes" on public.cafes;
create policy "Signed-in users can read cafes"
  on public.cafes for select
  to authenticated
  using (true);

drop policy if exists "Signed-in users can add cafes" on public.cafes;
create policy "Signed-in users can add cafes"
  on public.cafes for insert
  to authenticated
  with check (true);

-- Reviews: signed-in users can read. A user edits only their own reviews.
drop policy if exists "Signed-in users can read reviews" on public.reviews;
create policy "Signed-in users can read reviews"
  on public.reviews for select
  to authenticated
  using (true);

drop policy if exists "Users can insert their own reviews" on public.reviews;
create policy "Users can insert their own reviews"
  on public.reviews for insert
  to authenticated
  with check (auth.uid() = user_id);

drop policy if exists "Users can update their own reviews" on public.reviews;
create policy "Users can update their own reviews"
  on public.reviews for update
  to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "Users can delete their own reviews" on public.reviews;
create policy "Users can delete their own reviews"
  on public.reviews for delete
  to authenticated
  using (auth.uid() = user_id);

-- Loot catalog: signed-in users can read. Nobody edits loot rows from the app.
drop policy if exists "Signed-in users can read loot" on public.loot;
create policy "Signed-in users can read loot"
  on public.loot for select
  to authenticated
  using (true);

-- UserLoot: a user reads and edits only their own loot progress.
drop policy if exists "Users can read their own loot" on public.user_loot;
create policy "Users can read their own loot"
  on public.user_loot for select
  to authenticated
  using (auth.uid() = user_id);

drop policy if exists "Users can insert their own loot" on public.user_loot;
create policy "Users can insert their own loot"
  on public.user_loot for insert
  to authenticated
  with check (auth.uid() = user_id);

drop policy if exists "Users can update their own loot" on public.user_loot;
create policy "Users can update their own loot"
  on public.user_loot for update
  to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

grant usage on schema public to authenticated;
grant select, insert, update on public.users to authenticated;
grant select, insert on public.cafes to authenticated;
grant select, insert, update, delete on public.reviews to authenticated;
grant select on public.loot to authenticated;
grant select, insert, update on public.user_loot to authenticated;

insert into public.loot (name, rule, target) values
  ('First Sip', 'Write 1 review', 1),
  ('Local Regular', 'Review one café on 5 different days', 5),
  ('Explorer', 'Review 10 different cafés', 10),
  ('Bean Traveler', 'Review beans from 5 countries', 5),
  ('Early Bird', 'Review before 8 a.m. on 5 days', 5),
  ('Cold Snap', 'Review 5 iced drinks', 5)
on conflict (name) do nothing;

-- Cup photos. Existing projects that already ran this file should run reviews.sql.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'review-photos',
  'review-photos',
  true,
  5242880,
  array['image/jpeg', 'image/png', 'image/heic', 'image/webp']
)
on conflict (id) do nothing;

drop policy if exists "Anyone can read review photos" on storage.objects;
create policy "Anyone can read review photos"
  on storage.objects for select
  using (bucket_id = 'review-photos');

drop policy if exists "Users can upload their review photos" on storage.objects;
create policy "Users can upload their review photos"
  on storage.objects for insert
  to authenticated
  with check (
    bucket_id = 'review-photos'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

drop policy if exists "Users can update their review photos" on storage.objects;
create policy "Users can update their review photos"
  on storage.objects for update
  to authenticated
  using (
    bucket_id = 'review-photos'
    and (storage.foldername(name))[1] = auth.uid()::text
  )
  with check (
    bucket_id = 'review-photos'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

drop policy if exists "Users can delete their review photos" on storage.objects;
create policy "Users can delete their review photos"
  on storage.objects for delete
  to authenticated
  using (
    bucket_id = 'review-photos'
    and (storage.foldername(name))[1] = auth.uid()::text
  );
