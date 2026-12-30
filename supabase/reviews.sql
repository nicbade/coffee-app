-- Brewgoblin reviews step.
-- Run this in the Supabase SQL editor if you already ran schema.sql.
-- It adds the MapKit place identifier on cafés and a photo bucket for cup reviews.

alter table public.cafes
  add column if not exists place_identifier text;

do $$
begin
  if not exists (
    select 1
    from pg_constraint
    where conname = 'cafes_place_identifier_key'
  ) then
    alter table public.cafes
      add constraint cafes_place_identifier_key unique (place_identifier);
  end if;
end $$;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'review-photos',
  'review-photos',
  true,
  5242880,
  array['image/jpeg', 'image/png', 'image/heic', 'image/webp']
)
on conflict (id) do update
set
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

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
