-- ═══════════════════════════════════════════════════════════════════════
-- Auto Market — Supabase schema (Postgres + Auth + Storage + Realtime)
-- Run in Supabase SQL Editor, or via `supabase db push`.
-- Security model: RLS on EVERY table. Admin power comes ONLY from
-- profiles.role = 'admin' checked server-side — never from the app.
-- ═══════════════════════════════════════════════════════════════════════

create extension if not exists pgcrypto;

-- ── Profiles (extends auth.users) ───────────────────────────────────────
create table if not exists public.profiles (
  id          uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default '',
  phone       text,
  avatar_url  text,
  role        text not null default 'user' check (role in ('user','dealer','admin')),
  is_verified boolean not null default false,   -- dealer badge, set by admin
  city        text,
  rating      numeric(2,1) not null default 5.0,
  is_blocked  boolean not null default false,
  created_at  timestamptz not null default now()
);

-- ── Brands & models (admin-managed catalog) ─────────────────────────────
create table if not exists public.brands (
  id         uuid primary key default gen_random_uuid(),
  name_ar    text not null,
  name_en    text not null,
  logo_url   text,
  sort_order int not null default 0,
  is_active  boolean not null default true,
  created_at timestamptz not null default now()
);
create table if not exists public.models (
  id       uuid primary key default gen_random_uuid(),
  brand_id uuid not null references public.brands(id) on delete cascade,
  name_ar  text not null,
  name_en  text,
  body_type text, -- سيدان / SUV / هاتشباك / كوبيه / بيك أب / فان / شاحنات
  is_active boolean not null default true
);

-- ── Cars (ads) ──────────────────────────────────────────────────────────
create table if not exists public.cars (
  id            uuid primary key default gen_random_uuid(),
  seller_id     uuid not null references public.profiles(id) on delete cascade,
  brand_id      uuid not null references public.brands(id),
  model_id      uuid not null references public.models(id),
  trim          text,
  year          int  not null check (year between 1980 and 2100),
  price         numeric(14,2) not null check (price > 0), -- local currency
  price_usd     numeric(14,2),                            -- computed display
  km            int not null default 0 check (km >= 0),
  condition     text not null check (condition in ('new','used')),
  fuel          text not null,        -- بنزين/ديزل/كهرباء/هجين
  transmission  text not null,        -- أوتوماتيك/عادي
  body_type     text not null,
  city          text not null,
  color         text not null,
  engine        text,
  images        text[] not null default '{}',   -- ≤15 Storage URLs
  video_url     text,
  body_parts    jsonb not null default '{}',    -- {hood:'original'|'painted'|'putty'|'replaced', ...}
  description   text,
  seller_phone  text,
  status        text not null default 'pending'
                check (status in ('pending','published','rejected','sold')),
  reject_reason text,
  is_featured   boolean not null default false,
  views         int not null default 0,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  constraint cars_images_max check (cardinality(images) <= 15)
);

-- ── Favorites, saved searches, conversations, messages, reports ─────────
create table if not exists public.favorites (
  user_id uuid not null references public.profiles(id) on delete cascade,
  car_id  uuid not null references public.cars(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, car_id)
);
create table if not exists public.saved_searches (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  filters jsonb not null default '{}',
  alert_enabled boolean not null default true,
  created_at timestamptz not null default now()
);
create table if not exists public.conversations (
  id uuid primary key default gen_random_uuid(),
  car_id uuid references public.cars(id) on delete set null,
  buyer_id uuid not null references public.profiles(id) on delete cascade,
  seller_id uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now(),
  constraint conv_buyer_ne_seller check (buyer_id <> seller_id)
);
create table if not exists public.messages (
  id uuid primary key default gen_random_uuid(),
  conversation_id uuid not null references public.conversations(id) on delete cascade,
  sender_id uuid not null references public.profiles(id) on delete cascade,
  body text not null check (char_length(body) between 1 and 2000),
  is_read boolean not null default false,
  created_at timestamptz not null default now()
);
create table if not exists public.reports (
  id uuid primary key default gen_random_uuid(),
  reporter_id uuid not null references public.profiles(id) on delete cascade,
  car_id uuid references public.cars(id) on delete cascade,
  reported_user_id uuid references public.profiles(id) on delete cascade,
  reason text not null,
  details text,
  status text not null default 'open' check (status in ('open','resolved','dismissed')),
  created_at timestamptz not null default now()
);
create table if not exists public.blocks (
  blocker_id uuid not null references public.profiles(id) on delete cascade,
  blocked_id uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (blocker_id, blocked_id)
);
create table if not exists public.push_tokens (
  user_id uuid not null references public.profiles(id) on delete cascade,
  token text not null,
  platform text not null check (platform in ('android','ios')),
  primary key (user_id, token)
);
create table if not exists public.app_settings (
  key text primary key,
  value jsonb not null
);

-- ── Indexes for fast search/filter ──────────────────────────────────────
create index if not exists idx_cars_published_created on public.cars(status, created_at desc);
create index if not exists idx_cars_brand_year_price on public.cars(brand_id, year, price);
create index if not exists idx_cars_filter on public.cars(condition, fuel, transmission, city, color, km);
create index if not exists idx_cars_seller_status on public.cars(seller_id, status);
create index if not exists idx_messages_conv_created on public.messages(conversation_id, created_at);
create index if not exists idx_reports_status on public.reports(status, created_at desc);

-- Idempotent seeds: prevent duplicate brands/models when schema is re-run.
create unique index if not exists brands_name_en_key on public.brands(name_en);
create unique index if not exists models_brand_name_key on public.models(brand_id, name_ar);

-- ── Helpers ─────────────────────────────────────────────────────────────
create or replace function public.is_admin(uid uuid default auth.uid())
returns boolean language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.profiles p where p.id = uid and p.role = 'admin' and not p.is_blocked);
$$;
create or replace function public.is_active_user(uid uuid default auth.uid())
returns boolean language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.profiles p where p.id = uid and not p.is_blocked);
$$;
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles (id, display_name, phone)
  values (new.id, coalesce(new.raw_user_meta_data->>'display_name',''), new.phone)
  on conflict (id) do nothing;
  return new;
end $$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
  for each row execute function public.handle_new_user();
create or replace function public.touch_updated_at()
returns trigger language plpgsql as $$ begin new.updated_at = now(); return new; end $$;
drop trigger if exists trg_cars_touch on public.cars;
create trigger trg_cars_touch before update on public.cars
  for each row execute function public.touch_updated_at();

-- ── Privilege guards (defense in depth beyond RLS) ──────────────────────
-- RLS policies alone cannot stop a row owner from updating protected
-- columns on their OWN row (e.g. profiles.role = 'admin'). These triggers
-- pin protected columns back to their old/default values for non-admins.
-- Service role / SQL editor (auth.uid() is null) and admins are exempt.
create or replace function public.guard_profile_insert()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  if auth.uid() is not null and not public.is_admin() then
    new.role := 'user';
    new.is_verified := false;
    new.is_blocked := false;
    new.rating := 5.0;
  end if;
  return new;
end $$;
drop trigger if exists trg_guard_profile_insert on public.profiles;
create trigger trg_guard_profile_insert before insert on public.profiles
  for each row execute function public.guard_profile_insert();

create or replace function public.guard_profile_update()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  if auth.uid() is null then return new; end if;
  if public.is_admin() then
    if old.id = auth.uid() and (
      new.role is distinct from old.role or
      new.is_blocked is distinct from old.is_blocked
    ) then
      raise exception 'self moderation is not allowed' using errcode = '42501';
    end if;
    if old.role = 'admin' and not old.is_blocked
       and (new.role <> 'admin' or new.is_blocked) then
      perform pg_advisory_xact_lock(614205, 1);
      if (select count(*) from public.profiles
          where role = 'admin' and not is_blocked and id <> old.id) = 0 then
        raise exception 'cannot remove the last active administrator' using errcode = '23514';
      end if;
    end if;
    return new;
  end if;
  if new.role is distinct from old.role then new.role := old.role; end if;
  if new.is_verified is distinct from old.is_verified then new.is_verified := old.is_verified; end if;
  if new.is_blocked is distinct from old.is_blocked then new.is_blocked := old.is_blocked; end if;
  if new.rating is distinct from old.rating then new.rating := old.rating; end if;
  return new;
end $$;
drop trigger if exists trg_guard_profile_update on public.profiles;
create trigger trg_guard_profile_update before update on public.profiles
  for each row execute function public.guard_profile_update();

-- Privileged account moderation: never expose role mutation as a direct client
-- update. A transaction-scoped lock prevents concurrent actions removing the
-- final active administrator.
create or replace function public.admin_manage_profile(
  p_user_id uuid,
  p_role text,
  p_is_blocked boolean,
  p_is_verified boolean
) returns public.profiles
language plpgsql security definer set search_path = public as $$
declare
  target public.profiles;
  active_admins integer;
begin
  if auth.uid() is null or not public.is_admin() then
    raise exception 'administrator permission required' using errcode = '42501';
  end if;
  if auth.uid() = p_user_id then
    raise exception 'self moderation is not allowed' using errcode = '22023';
  end if;
  if p_role not in ('user', 'dealer', 'admin') then
    raise exception 'invalid account role' using errcode = '22023';
  end if;

  perform pg_advisory_xact_lock(614205, 1);
  select * into target from public.profiles where id = p_user_id for update;
  if not found then
    raise exception 'profile not found' using errcode = 'P0002';
  end if;

  if target.role = 'admin' and not target.is_blocked
     and (p_role <> 'admin' or p_is_blocked) then
    select count(*) into active_admins
      from public.profiles
      where role = 'admin' and not is_blocked and id <> p_user_id;
    if active_admins = 0 then
      raise exception 'cannot remove the last active administrator' using errcode = '23514';
    end if;
  end if;

  update public.profiles
    set role = p_role,
        is_blocked = p_is_blocked,
        is_verified = (p_role = 'dealer' and p_is_verified)
    where id = p_user_id
    returning * into target;
  return target;
end $$;
revoke all on function public.admin_manage_profile(uuid, text, boolean, boolean) from public;
grant execute on function public.admin_manage_profile(uuid, text, boolean, boolean) to authenticated;

create or replace function public.guard_car_insert()
returns trigger language plpgsql as $$
begin
  -- Owners may only create ads in 'pending' state; featuring/moderation
  -- fields are admin-controlled (the RLS insert policy enforces this too).
  if auth.uid() is not null then
    new.status := 'pending';
    new.is_featured := false;
    new.views := 0;
  end if;
  return new;
end $$;
drop trigger if exists trg_guard_car_insert on public.cars;
create trigger trg_guard_car_insert before insert on public.cars
  for each row execute function public.guard_car_insert();

create or replace function public.guard_car_update()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  if auth.uid() is null or public.is_admin() then return new; end if;
  -- Owners edit ad content, but moderation fields stay server-controlled:
  -- an owner must not publish/reject their own ad or feature it.
  if new.status is distinct from old.status then new.status := old.status; end if;
  if new.is_featured is distinct from old.is_featured then new.is_featured := old.is_featured; end if;
  if new.views is distinct from old.views then new.views := old.views; end if;
  if new.seller_id is distinct from old.seller_id then new.seller_id := old.seller_id; end if;
  return new;
end $$;
drop trigger if exists trg_guard_car_update on public.cars;
create trigger trg_guard_car_update before update on public.cars
  for each row execute function public.guard_car_update();

-- ── Row Level Security: enabled everywhere ──────────────────────────────
-- Table privileges for the API roles. New Supabase projects created via
-- the dashboard no longer auto-grant these to anon/authenticated, and the
-- publishable (sb_publishable_*) key maps to the `anon` role — without
-- these grants every REST call fails with 42501 permission denied even
-- when RLS policies would allow the row. RLS still decides row visibility;
-- these grants only open the table door. Safe to re-run.
grant select on public.profiles, public.brands, public.models, public.cars,
  public.app_settings to anon, authenticated;
grant select, insert, update, delete on public.profiles, public.cars,
  public.favorites, public.saved_searches, public.conversations,
  public.messages, public.reports, public.blocks, public.push_tokens
  to authenticated;
grant select, insert, update, delete on public.brands, public.models,
  public.app_settings to authenticated; -- still gated to admins by RLS

alter table public.profiles       enable row level security;
alter table public.brands         enable row level security;
alter table public.models         enable row level security;
alter table public.cars           enable row level security;
alter table public.favorites      enable row level security;
alter table public.saved_searches enable row level security;
alter table public.conversations  enable row level security;
alter table public.messages       enable row level security;
alter table public.reports        enable row level security;
alter table public.blocks         enable row level security;
alter table public.push_tokens    enable row level security;
alter table public.app_settings   enable row level security;

-- Policies are dropped first so this script is safely re-runnable on a
-- project where an earlier version of the schema was already applied
-- (CREATE POLICY alone fails with "already exists" on the second run).
drop policy if exists "profiles read" on public.profiles;
drop policy if exists "profiles insert own" on public.profiles;
drop policy if exists "profiles update own" on public.profiles;
drop policy if exists "brands read" on public.brands;
drop policy if exists "brands admin write" on public.brands;
drop policy if exists "models read" on public.models;
drop policy if exists "models admin write" on public.models;
drop policy if exists "cars read published" on public.cars;
drop policy if exists "cars insert own" on public.cars;
drop policy if exists "cars update own" on public.cars;
drop policy if exists "cars delete own/admin" on public.cars;
drop policy if exists "fav own" on public.favorites;
drop policy if exists "saved own" on public.saved_searches;
drop policy if exists "tokens own" on public.push_tokens;
drop policy if exists "conv participants" on public.conversations;
drop policy if exists "conv create" on public.conversations;
drop policy if exists "msg participants read" on public.messages;
drop policy if exists "msg send participant" on public.messages;
drop policy if exists "reports insert" on public.reports;
drop policy if exists "reports read own/admin" on public.reports;
drop policy if exists "reports admin update" on public.reports;
drop policy if exists "blocks own" on public.blocks;
drop policy if exists "settings read" on public.app_settings;
drop policy if exists "settings admin write" on public.app_settings;

-- profiles: anyone reads public info; owner/admin updates; no self role escalation
create policy "profiles read"   on public.profiles for select using (true);
create policy "profiles insert own" on public.profiles for insert with check (auth.uid() = id);
create policy "profiles update own" on public.profiles for update
  using ((auth.uid() = id and public.is_active_user()) or public.is_admin())
  with check ((auth.uid() = id and public.is_active_user()) or public.is_admin());
-- role/is_verified/is_blocked/rating additionally locked by
-- trg_guard_profile_update: non-admins cannot change them, even on their
-- own row (this policy alone cannot express column-level protection).

-- brands/models: public read, admin write only
create policy "brands read"  on public.brands for select using (is_active);
create policy "brands admin write" on public.brands for all using (public.is_admin()) with check (public.is_admin());
create policy "models read"  on public.models for select using (is_active);
create policy "models admin write" on public.models for all using (public.is_admin()) with check (public.is_admin());

-- cars: published are public; owners CRUD own; admins moderate everything
create policy "cars read published" on public.cars for select
  using (status = 'published' or auth.uid() = seller_id or public.is_admin());
create policy "cars insert own" on public.cars for insert
  with check (auth.uid() = seller_id and public.is_active_user() and status = 'pending');
create policy "cars update own" on public.cars for update
  using ((auth.uid() = seller_id and public.is_active_user()) or public.is_admin())
  with check ((auth.uid() = seller_id and public.is_active_user()) or public.is_admin());
create policy "cars delete own/admin" on public.cars for delete
  using ((auth.uid() = seller_id and public.is_active_user()) or public.is_admin());

-- favorites / saved searches / tokens: owner only
create policy "fav own" on public.favorites for all
  using (auth.uid() = user_id and public.is_active_user())
  with check (auth.uid() = user_id and public.is_active_user());
create policy "saved own" on public.saved_searches for all
  using (auth.uid() = user_id and public.is_active_user())
  with check (auth.uid() = user_id and public.is_active_user());
create policy "tokens own" on public.push_tokens for all
  using (auth.uid() = user_id and public.is_active_user())
  with check (auth.uid() = user_id and public.is_active_user());

-- conversations/messages: participants only (Realtime respects RLS too)
create policy "conv participants" on public.conversations for select
  using (auth.uid() in (buyer_id, seller_id) or public.is_admin());
create policy "conv create" on public.conversations for insert
  with check (auth.uid() = buyer_id and public.is_active_user() and auth.uid() <> seller_id);
create policy "msg participants read" on public.messages for select
  using (exists (select 1 from public.conversations c
                 where c.id = conversation_id and auth.uid() in (c.buyer_id, c.seller_id))
         or public.is_admin());
create policy "msg send participant" on public.messages for insert
  with check (auth.uid() = sender_id and public.is_active_user() and exists (
    select 1 from public.conversations c
    where c.id = conversation_id and auth.uid() in (c.buyer_id, c.seller_id)));

-- reports: reporter inserts/reads own; admins see all
create policy "reports insert" on public.reports for insert with check (auth.uid() = reporter_id and public.is_active_user());
create policy "reports read own/admin" on public.reports for select
  using (auth.uid() = reporter_id or public.is_admin());
create policy "reports admin update" on public.reports for update
  using (public.is_admin()) with check (public.is_admin());

-- blocks: owner only
create policy "blocks own" on public.blocks for all
  using (auth.uid() = blocker_id and public.is_active_user())
  with check (auth.uid() = blocker_id and public.is_active_user());

-- app settings: public read (rates, feature flags), admin write
create policy "settings read" on public.app_settings for select using (true);
create policy "settings admin write" on public.app_settings for all
  using (public.is_admin()) with check (public.is_admin());

-- ── Storage bucket for car photos (create in dashboard or SQL) ──────────
insert into storage.buckets (id, name, public) values ('car-images','car-images', true)
on conflict (id) do nothing;
drop policy if exists "car images public read" on storage.objects;
create policy "car images public read" on storage.objects for select
  using (bucket_id = 'car-images');
drop policy if exists "car images upload own folder" on storage.objects;
create policy "car images upload own folder" on storage.objects for insert
  with check (bucket_id = 'car-images' and auth.uid()::text = (storage.foldername(name))[1]);
drop policy if exists "car images delete own" on storage.objects;
create policy "car images delete own" on storage.objects for delete
  using (bucket_id = 'car-images' and auth.uid()::text = (storage.foldername(name))[1]);

-- Realtime for chat
-- Guarded so re-running this script does not fail when already added.
do $$ begin
  alter publication supabase_realtime add table public.messages;
exception when others then null;
end $$;

-- ── Settings seed ───────────────────────────────────────────────────────
-- MUST stay in sync with AppConfig (lib/core/config/app_config.dart):
-- Syria, new Syrian pound, CBS official bulletin rate 1 USD = 134 SYP
-- (bulletin dated 26 Dec 2026). Update both places when the rate changes.
-- Upsert (not do-nothing) so re-running repairs older wrong seeds.
insert into public.app_settings (key, value) values
  ('usd_to_local_rate', '134'::jsonb),
  ('country_code', '"SY"'::jsonb),
  ('local_currency', '"SYP"'::jsonb)
on conflict (key) do update set value = excluded.value;

-- ── Seed: popular brands & models (admin can extend anytime) ────────────
insert into public.brands (name_ar, name_en, sort_order) values
 ('تويوتا','Toyota',1),('هيونداي','Hyundai',2),('كيا','Kia',3),('نيسان','Nissan',4),
 ('مرسيدس','Mercedes',5),('BMW','BMW',6),('أودي','Audi',7),('تسلا','Tesla',8),
 ('فورد','Ford',9),('هوندا','Honda',10),('BYD','BYD',11),('شيري','Chery',12),
 ('MG','MG',13),('هافال','Haval',14),('جيلي','Geely',15),('شيفروليه','Chevrolet',16),
 ('لكزس','Lexus',17),('رينج روفر','Land Rover',18),('فولكس فاجن','Volkswagen',19),('مازدا','Mazda',20)
on conflict do nothing;

insert into public.models (brand_id, name_ar, body_type)
select b.id, m.name_ar, m.body_type from public.brands b
join (values
 ('Toyota','كامري','سيدان'),('Toyota','كورولا','سيدان'),('Toyota','لاندكروزر','SUV'),('Toyota','راف فور','SUV'),('Toyota','هايلوكس','بيك أب'),('Toyota','C-HR','SUV'),
 ('Hyundai','النترا','سيدان'),('Hyundai','سوناتا','سيدان'),('Hyundai','توسان','SUV'),('Hyundai','سانتا في','SUV'),('Hyundai','أكسنت','سيدان'),
 ('Kia','سيراتو','سيدان'),('Kia','K5','سيدان'),('Kia','سبورتاج','SUV'),('Kia','سورينتو','SUV'),
 ('Nissan','باترول','SUV'),('Nissan','التيما','سيدان'),('Nissan','صني','سيدان'),('Nissan','ماكسيما','سيدان'),
 ('Mercedes','C-Class','سيدان'),('Mercedes','E-Class','سيدان'),('Mercedes','S-Class','سيدان'),('Mercedes','GLC','SUV'),
 ('BMW','3 Series','سيدان'),('BMW','5 Series','سيدان'),('BMW','X5','SUV'),('BMW','X3','SUV'),
 ('Audi','A4','سيدان'),('Audi','A6','سيدان'),('Audi','Q5','SUV'),('Audi','Q7','SUV'),
 ('Tesla','Model 3','سيدان'),('Tesla','Model Y','SUV'),('Tesla','Model S','سيدان'),
 ('Ford','F-150','بيك أب'),('Ford','موستانج','كوبيه'),('Ford','إكسبلورر','SUV'),
 ('Honda','أكورد','سيدان'),('Honda','سيفيك','سيدان'),('Honda','CR-V','SUV'),
 ('BYD','Atto 3','SUV'),('BYD','Han','سيدان'),('BYD','Seal','سيدان')
) as m(en, name_ar, body_type) on m.en = b.name_en
where not exists (select 1 from public.models x where x.brand_id = b.id and x.name_ar = m.name_ar);
