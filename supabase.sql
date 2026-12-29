-- Kaa Nairobi: shared listings and photos. Run in Supabase > SQL Editor.
-- Safe to run again: it updates the rules and keeps your listings.
-- Visitors see approved listings only. Hosts manage their own.
-- You approve a listing by ticking "approved" in the Table Editor.

create table if not exists public.listings (
  id uuid primary key default gen_random_uuid(),
  host uuid not null default auth.uid() references auth.users (id) on delete cascade,
  title text not null check (char_length(btrim(title)) between 1 and 60),
  area text not null check (area in ('Westlands','Parklands','Kilimani','Kileleshwa','Lavington','City centre','South B','Gigiri','Runda','Roysambu','Lang''ata','Karen','Syokimau')),
  price integer not null check (price between 1 and 10000000),
  guests smallint not null check (guests between 1 and 20),
  needs smallint[] not null default '{}' check (needs <@ array[0,1,2,3,4,5]::smallint[]),
  description text not null default '' check (char_length(description) <= 220),
  phone text not null check (phone ~ '^[1-9][0-9]{9,14}$'),
  link text not null default '' check (link = '' or link ~ '^https://(www\.)?(airbnb\.[a-z]{2,3}(\.[a-z]{2})?|abnb\.me)/' and char_length(link) <= 500),
  approved boolean not null default false,
  created_at timestamptz not null default now()
);
create index if not exists listings_host on public.listings (host);

alter table public.listings add column if not exists photos text[] not null default '{}' check (cardinality(photos) <= 5);

alter table public.listings enable row level security;

drop policy if exists "Everyone reads approved listings" on public.listings;
create policy "Everyone reads approved listings" on public.listings
  for select to anon, authenticated using (approved);
drop policy if exists "Hosts read their own" on public.listings;
create policy "Hosts read their own" on public.listings
  for select to authenticated using (host = (select auth.uid()));
drop policy if exists "Hosts add their own" on public.listings;
create policy "Hosts add their own" on public.listings
  for insert to authenticated with check (host = (select auth.uid()));
drop policy if exists "Hosts edit their own" on public.listings;
create policy "Hosts edit their own" on public.listings
  for update to authenticated using (host = (select auth.uid())) with check (host = (select auth.uid()));
drop policy if exists "Hosts remove their own" on public.listings;
create policy "Hosts remove their own" on public.listings
  for delete to authenticated using (host = (select auth.uid()));

-- Hosts cannot write the "approved" or "host" columns.
revoke all on public.listings from anon, authenticated;
grant select (id, title, area, price, guests, needs, description, phone, link, photos, approved, created_at) on public.listings to anon;
grant select, delete on public.listings to authenticated;
grant insert (title, area, price, guests, needs, description, phone, link, photos) on public.listings to authenticated;
grant update (title, area, price, guests, needs, description, phone, link, photos) on public.listings to authenticated;
grant all on public.listings to service_role;

-- An edited listing needs approval again. Each host can have up to 10.
create or replace function public.listings_guard() returns trigger
language plpgsql set search_path = '' as $$
begin
  if current_user = 'authenticated' then
    new.approved := false;
    if exists (select 1 from unnest(new.photos) p where p is null or p not like new.host::text || '/%') then
      raise exception 'Photos must be your own uploads.';
    end if;
    if tg_op = 'INSERT' and (select count(*) from public.listings where host = new.host) >= 10 then
      raise exception 'You can have up to 10 listings.';
    end if;
  end if;
  return new;
end $$;
create or replace trigger listings_guard before insert or update on public.listings
  for each row execute function public.listings_guard();

-- Photos: a public folder of JPEGs. Each host writes only to their own subfolder,
-- and cannot swap a photo that an approved listing is using.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('photos', 'photos', true, 3145728, array['image/jpeg'])
on conflict (id) do nothing;

drop policy if exists "Hosts see their own photos" on storage.objects;
create policy "Hosts see their own photos" on storage.objects
  for select to authenticated using (bucket_id = 'photos' and (storage.foldername(name))[1] = (select auth.uid())::text);
drop policy if exists "Hosts add photos" on storage.objects;
create policy "Hosts add photos" on storage.objects
  for insert to authenticated with check (bucket_id = 'photos' and (storage.foldername(name))[1] = (select auth.uid())::text and not exists (select 1 from public.listings l where l.approved and storage.objects.name = any (l.photos)));
drop policy if exists "Hosts remove photos" on storage.objects;
create policy "Hosts remove photos" on storage.objects
  for delete to authenticated using (bucket_id = 'photos' and (storage.foldername(name))[1] = (select auth.uid())::text and not exists (select 1 from public.listings l where l.approved and storage.objects.name = any (l.photos)));
