-- Digital Display moves to the shared Digital Arts login (Supabase da-workforce), 25 Dec 2026.
-- Same tables/functions as on da-connect (dn_ prefix). Customer files live in their own Google Drive;
-- the few old uploads stay in da-connect's public bucket "dn-media" (read-only, see config.js filesBase).

create table if not exists public.dn_orgs (
  id uuid primary key default gen_random_uuid(),
  name text not null default 'My business' check (length(name) between 1 and 120),
  created_by uuid not null default auth.uid(),
  created_at timestamptz not null default now(),
  plan text not null default 'free' check (plan in ('free','starter','business','enterprise')),
  kind text not null default 'shop' check (kind in ('shop','hotel')),
  hotel jsonb not null default '{}'::jsonb
);
create table if not exists public.dn_members (
  org_id uuid not null references public.dn_orgs(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null default 'owner' check (role in ('owner','editor')),
  created_at timestamptz not null default now(),
  primary key (org_id, user_id)
);
create index if not exists dn_members_user_idx on public.dn_members(user_id);
create table if not exists public.dn_playlists (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.dn_orgs(id) on delete cascade,
  name text not null default 'Main' check (length(name) between 1 and 120),
  config jsonb not null default '{"ads": [], "playlist": [], "settings": {}}'::jsonb,
  version integer not null default 1,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists dn_playlists_org_idx on public.dn_playlists(org_id);
create table if not exists public.dn_media (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.dn_orgs(id) on delete cascade,
  key text not null unique,
  name text not null,
  type text not null check (type in ('image','video')),
  size bigint not null default 0,
  created_at timestamptz not null default now()
);
create index if not exists dn_media_org_idx on public.dn_media(org_id);
create table if not exists public.dn_screens (
  id uuid primary key default gen_random_uuid(),
  org_id uuid references public.dn_orgs(id) on delete cascade,
  name text not null default 'TV' check (length(name) between 1 and 120),
  playlist_id uuid references public.dn_playlists(id) on delete set null,
  secret_hash text not null unique,
  pair_code text,
  code_expires timestamptz,
  paired_at timestamptz,
  last_seen timestamptz,
  info jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  mode text not null default 'on' check (mode in ('on','off')),
  pin text not null default lpad((floor(random() * 10000))::int::text, 4, '0'),
  mode_next text check (mode_next in ('on','off')),
  mode_at timestamptz,
  role text not null default 'display' check (role in ('display','room')),
  room text check (length(room) <= 40),
  grp text check (length(grp) <= 40),
  guest_name text check (length(guest_name) <= 120),
  guest_msg text check (length(guest_msg) <= 400),
  guest_until timestamptz,
  guest_occasion text check (guest_occasion in ('birthday','anniversary','honeymoon'))
);
create unique index if not exists dn_screens_code_idx on public.dn_screens(pair_code) where pair_code is not null;
create index if not exists dn_screens_org_idx on public.dn_screens(org_id);
create index if not exists dn_screens_playlist_idx on public.dn_screens(playlist_id);
create table if not exists public.dn_settings (key text primary key, value jsonb not null default '{}'::jsonb);
create table if not exists public.dn_sources (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.dn_orgs(id) on delete cascade,
  kind text not null check (kind in ('gdrive','gfile','url')),
  ref text not null check (length(ref) between 1 and 2000),
  name text not null default '' check (length(name) <= 300),
  created_at timestamptz not null default now()
);
create index if not exists dn_sources_org on public.dn_sources(org_id);

-- helpers
create or replace function public.dn_is_member(p_org uuid) returns boolean
language sql stable security definer set search_path to '' as $$
  select exists (select 1 from public.dn_members m where m.org_id = p_org and m.user_id = auth.uid());
$$;
create or replace function public.dn_path_org(p_name text) returns uuid
language plpgsql immutable set search_path to '' as $$
begin
  return split_part(p_name, '/', 1)::uuid;
exception when others then
  return null;
end $$;
create or replace function public.dn_playlist_touch() returns trigger
language plpgsql set search_path to '' as $$
begin
  new.version := old.version + 1;
  new.updated_at := now();
  return new;
end $$;
create or replace function public.dn_screen_check() returns trigger
language plpgsql set search_path to '' as $$
begin
  if new.playlist_id is not null and not exists (
       select 1 from public.dn_playlists p where p.id = new.playlist_id and p.org_id = new.org_id) then
    raise exception 'playlist belongs to another account';
  end if;
  return new;
end $$;
drop trigger if exists dn_playlists_touch on public.dn_playlists;
create trigger dn_playlists_touch before update on public.dn_playlists for each row execute function public.dn_playlist_touch();
drop trigger if exists dn_screens_check on public.dn_screens;
create trigger dn_screens_check before insert or update on public.dn_screens for each row execute function public.dn_screen_check();

create or replace function public.dn_bootstrap(p_name text default null) returns jsonb
language plpgsql security definer set search_path to '' as $$
declare
  v_uid uuid := auth.uid();
  v_org uuid;
begin
  if v_uid is null then raise exception 'login required'; end if;
  select m.org_id into v_org from public.dn_members m where m.user_id = v_uid order by m.created_at limit 1;
  if v_org is null then
    insert into public.dn_orgs(name, created_by)
      values (coalesce(nullif(trim(p_name), ''), 'My business'), v_uid) returning id into v_org;
    insert into public.dn_members(org_id, user_id, role) values (v_org, v_uid, 'owner');
    insert into public.dn_playlists(org_id, name) values (v_org, 'Main');
  end if;
  return jsonb_build_object('org_id', v_org);
end $$;

create or replace function public.dn_claim_screen(p_code text, p_name text, p_org uuid) returns jsonb
language plpgsql security definer set search_path to '' as $$
declare
  s public.dn_screens%rowtype;
  v_pl uuid;
begin
  if auth.uid() is null then raise exception 'login required'; end if;
  if not public.dn_is_member(p_org) then raise exception 'not allowed'; end if;
  p_code := regexp_replace(coalesce(p_code, ''), '\D', '', 'g');
  select * into s from public.dn_screens
   where pair_code = p_code and org_id is null and code_expires > now() for update;
  if not found then raise exception 'code not found or expired'; end if;
  select id into v_pl from public.dn_playlists where org_id = p_org order by created_at limit 1;
  update public.dn_screens
     set org_id = p_org, name = coalesce(nullif(trim(p_name), ''), 'TV'), playlist_id = v_pl,
         paired_at = now(), pair_code = null, code_expires = null
   where id = s.id;
  return jsonb_build_object('id', s.id);
end $$;

create or replace function public.dn_set_mode(p_screen uuid, p_mode text, p_delay integer default 0) returns jsonb
language plpgsql security definer set search_path to '' as $$
declare s public.dn_screens%rowtype;
begin
  select * into s from public.dn_screens where id = p_screen;
  if not found or s.org_id is null or not public.dn_is_member(s.org_id) then raise exception 'not allowed'; end if;
  if p_mode is null then
    update public.dn_screens set mode_next = null, mode_at = null where id = p_screen;
  elsif p_mode not in ('on','off') then
    raise exception 'bad mode';
  elsif coalesce(p_delay, 0) <= 0 then
    update public.dn_screens set mode = p_mode, mode_next = null, mode_at = null where id = p_screen;
  else
    update public.dn_screens set mode_next = p_mode, mode_at = now() + make_interval(secs => least(p_delay, 86400)) where id = p_screen;
  end if;
  select * into s from public.dn_screens where id = p_screen;
  return jsonb_build_object('mode', s.mode, 'mode_next', s.mode_next, 'mode_in', greatest(0, ceil(extract(epoch from (s.mode_at - now())))));
end $$;

create or replace function public.dn_device_hello(p_secret text, p_info jsonb default '{}'::jsonb, p_version integer default null) returns jsonb
language plpgsql security definer set search_path to '' as $function$
declare
  v_hash text;
  s public.dn_screens%rowtype;
  p public.dn_playlists%rowtype;
  hp public.dn_playlists%rowtype;
  v_code text;
  v_try int := 0;
  v_email text;
  v_plan text;
  hs jsonb;
  v_items jsonb;
  v_house jsonb := null;
  v_org public.dn_orgs%rowtype;
  v_hotel jsonb := null;
  bc jsonb;
begin
  if p_secret is null or length(p_secret) < 32 or length(p_secret) > 128 then
    raise exception 'bad device secret';
  end if;
  v_hash := encode(extensions.digest(p_secret, 'sha256'), 'hex');
  if p_info is null or jsonb_typeof(p_info) <> 'object' or length(p_info::text) > 2000 then p_info := '{}'::jsonb; end if;

  select * into s from public.dn_screens where secret_hash = v_hash;
  if not found then
    delete from public.dn_screens where org_id is null and created_at < now() - interval '2 days';
    insert into public.dn_screens(secret_hash, info, last_seen) values (v_hash, p_info, now()) returning * into s;
  end if;

  if s.org_id is null then
    if s.pair_code is null or s.code_expires is null or s.code_expires < now() then
      loop
        v_try := v_try + 1;
        v_code := lpad((floor(random() * 900000) + 100000)::int::text, 6, '0');
        exit when not exists (select 1 from public.dn_screens where pair_code = v_code) or v_try > 20;
      end loop;
      update public.dn_screens set pair_code = v_code, code_expires = now() + interval '30 minutes',
             last_seen = now(), info = p_info where id = s.id returning * into s;
    else
      update public.dn_screens set last_seen = now(), info = p_info where id = s.id;
    end if;
    return jsonb_build_object('status', 'unpaired', 'code', s.pair_code, 'expires', s.code_expires);
  end if;

  update public.dn_screens set last_seen = now(), info = p_info,
         mode = case when mode_next is not null and mode_at <= now() then mode_next else mode end,
         mode_at = case when mode_next is not null and mode_at <= now() then null else mode_at end,
         mode_next = case when mode_next is not null and mode_at <= now() then null else mode_next end
   where id = s.id returning * into s;

  if s.playlist_id is not null then
    select * into p from public.dn_playlists where id = s.playlist_id;
  end if;
  if p.id is null then
    select * into p from public.dn_playlists where org_id = s.org_id order by created_at limit 1;
  end if;

  select u.email into v_email
    from public.dn_members m join auth.users u on u.id = m.user_id
   where m.org_id = s.org_id
   order by (m.role = 'owner') desc, m.created_at
   limit 1;

  -- Free plan: Digital Arts' own ads ("house ads") play between the customer's items
  select o.plan into v_plan from public.dn_orgs o where o.id = s.org_id;
  if v_plan = 'free' then
    select value into hs from public.dn_settings where key = 'house';
    if hs is not null and coalesce(hs->>'org', '') <> s.org_id::text then
      if hs ? 'org' then
        select * into hp from public.dn_playlists
         where org_id = (hs->>'org')::uuid and name = coalesce(hs->>'playlist', 'House ads')
         order by created_at limit 1;
      end if;
      if hp.id is not null then
        select jsonb_agg(jsonb_strip_nulls(jsonb_build_object('key', e->>'key', 'fid', e->>'fid', 'url', e->>'url', 'type', e->>'type', 'duration', e->>'duration')))
          into v_items
          from jsonb_array_elements(coalesce(hp.config->'playlist', '[]'::jsonb)) e
         where coalesce(e->>'key', e->>'fid', e->>'url', '') <> '' and coalesce(e->>'source', '') <> 'gfolder';
      end if;
      if v_items is null or jsonb_array_length(v_items) = 0 then
        v_items := coalesce(hs->'default', '[]'::jsonb);
      end if;
      v_house := jsonb_build_object('every', greatest(1, coalesce((hs->>'every')::int, 3)), 'items', v_items);
    end if;
  end if;

  select * into v_org from public.dn_orgs where id = s.org_id;
  if v_org.kind = 'hotel' then
    bc := v_org.hotel->'broadcast';
    if bc is not null and coalesce(bc->>'text', '') <> '' and coalesce((bc->>'until')::timestamptz, now() + interval '1 second') > now()
       and (coalesce(jsonb_array_length(bc->'groups'), 0) = 0 or (bc->'groups') ? coalesce(s.grp, '')) then
      bc := jsonb_build_object('text', bc->>'text', 'until', bc->>'until', 'style', coalesce(bc->>'style', 'info'));
    else
      bc := null;
    end if;
    v_hotel := jsonb_strip_nulls(jsonb_build_object(
      'role', s.role, 'room', s.room, 'group', s.grp,
      'name', v_org.hotel->>'name',
      'guest', case when coalesce(s.guest_name, '') <> '' and (s.guest_until is null or s.guest_until > now())
                    then jsonb_build_object('name', s.guest_name, 'message', s.guest_msg, 'occasion', s.guest_occasion, 'until', s.guest_until) end,
      'title', v_org.hotel->>'title', 'template', v_org.hotel->>'template',
      'wifi', case when coalesce(v_org.hotel->>'wifiSsid', '') <> '' then jsonb_build_object('ssid', v_org.hotel->>'wifiSsid', 'pass', v_org.hotel->>'wifiPass', 'sec', coalesce(v_org.hotel->>'wifiSec', 'WPA')) end,
      'startSecs', v_org.hotel->'startSecs', 'everyN', v_org.hotel->'everyN',
      'broadcast', bc,
      'info', v_org.hotel->'info', 'infoEvery', v_org.hotel->'infoEvery',
      'reviewUrl', nullif(v_org.hotel->>'reviewUrl', ''), 'orderUrl', nullif(v_org.hotel->>'orderUrl', ''),
      'events', (select jsonb_agg(ev) from jsonb_array_elements(coalesce(v_org.hotel->'events', '[]'::jsonb)) ev
                  where coalesce(ev->>'names', ev->>'title', '') <> ''
                    and (coalesce(ev->>'start', '') = '' or (ev->>'start')::timestamptz <= now())
                    and (coalesce(ev->>'end', '') = '' or (ev->>'end')::timestamptz > now())
                    and (coalesce(jsonb_array_length(ev->'groups'), 0) = 0 or (ev->'groups') ? coalesce(s.grp, '')))));
  end if;

  return jsonb_build_object(
    'status', 'paired',
    'hotel', v_hotel,
    'screen', jsonb_build_object('id', s.id, 'name', s.name),
    'org', (select jsonb_build_object('id', o.id, 'name', o.name) from public.dn_orgs o where o.id = s.org_id),
    'account', v_email,
    'playlist', p.name,
    'playlist_id', p.id,
    'mode', s.mode, 'mode_next', s.mode_next,
    'mode_in', case when s.mode_at is null then null else greatest(0, ceil(extract(epoch from (s.mode_at - now()))))::int end,
    'pin', s.pin,
    'plan', v_plan,
    'house', v_house,
    'version', coalesce(p.version, 0),
    'config', case when p.id is null then jsonb_build_object('settings', '{}'::jsonb, 'playlist', '[]'::jsonb, 'ads', '[]'::jsonb)
                   when p_version is not null and p_version = p.version then null
                   else p.config end
  );
end $function$;

-- function access
revoke all on function public.dn_bootstrap(text), public.dn_claim_screen(text, text, uuid), public.dn_set_mode(uuid, text, integer),
  public.dn_is_member(uuid), public.dn_device_hello(text, jsonb, integer) from public, anon;
grant execute on function public.dn_bootstrap(text), public.dn_claim_screen(text, text, uuid), public.dn_set_mode(uuid, text, integer),
  public.dn_is_member(uuid) to authenticated;
grant execute on function public.dn_device_hello(text, jsonb, integer) to anon, authenticated;

-- row level security + grants (same as da-connect)
alter table public.dn_orgs enable row level security;
alter table public.dn_members enable row level security;
alter table public.dn_playlists enable row level security;
alter table public.dn_media enable row level security;
alter table public.dn_screens enable row level security;
alter table public.dn_settings enable row level security;
alter table public.dn_sources enable row level security;

revoke all on public.dn_orgs, public.dn_members, public.dn_playlists, public.dn_media, public.dn_screens, public.dn_settings, public.dn_sources from anon, authenticated;
grant select, delete on public.dn_orgs to authenticated;
grant update (name, hotel) on public.dn_orgs to authenticated;
grant select on public.dn_members to authenticated;
grant select, insert, delete on public.dn_playlists to authenticated;
grant update (name, config) on public.dn_playlists to authenticated;
grant select, delete on public.dn_media to authenticated;
grant update (name) on public.dn_media to authenticated;
grant delete on public.dn_screens to authenticated;
grant select (id, org_id, name, playlist_id, pair_code, code_expires, paired_at, last_seen, info, created_at, mode, pin, mode_next, mode_at,
              role, room, grp, guest_name, guest_msg, guest_until, guest_occasion) on public.dn_screens to authenticated;
grant update (name, playlist_id, mode, role, room, grp, guest_name, guest_msg, guest_until, guest_occasion) on public.dn_screens to authenticated;
grant select, insert, delete on public.dn_sources to authenticated;

drop policy if exists dn_orgs_read on public.dn_orgs;
drop policy if exists dn_orgs_edit on public.dn_orgs;
drop policy if exists dn_members_read on public.dn_members;
drop policy if exists dn_playlists_all on public.dn_playlists;
drop policy if exists dn_media_read on public.dn_media;
drop policy if exists dn_media_del on public.dn_media;
drop policy if exists dn_screens_read on public.dn_screens;
drop policy if exists dn_screens_edit on public.dn_screens;
drop policy if exists dn_screens_del on public.dn_screens;
drop policy if exists dn_sources_read on public.dn_sources;
drop policy if exists dn_sources_add on public.dn_sources;
drop policy if exists dn_sources_del on public.dn_sources;
create policy dn_orgs_read on public.dn_orgs for select to authenticated using (public.dn_is_member(id));
create policy dn_orgs_edit on public.dn_orgs for update to authenticated using (public.dn_is_member(id)) with check (public.dn_is_member(id));
create policy dn_members_read on public.dn_members for select to authenticated using (user_id = auth.uid() or public.dn_is_member(org_id));
create policy dn_playlists_all on public.dn_playlists for all to authenticated using (public.dn_is_member(org_id)) with check (public.dn_is_member(org_id));
create policy dn_media_read on public.dn_media for select to authenticated using (public.dn_is_member(org_id));
create policy dn_media_del on public.dn_media for delete to authenticated using (public.dn_is_member(org_id));
create policy dn_screens_read on public.dn_screens for select to authenticated using (org_id is not null and public.dn_is_member(org_id));
create policy dn_screens_edit on public.dn_screens for update to authenticated using (org_id is not null and public.dn_is_member(org_id)) with check (public.dn_is_member(org_id));
create policy dn_screens_del on public.dn_screens for delete to authenticated using (org_id is not null and public.dn_is_member(org_id));
create policy dn_sources_read on public.dn_sources for select to authenticated using (public.dn_is_member(org_id));
create policy dn_sources_add on public.dn_sources for insert to authenticated with check (public.dn_is_member(org_id));
create policy dn_sources_del on public.dn_sources for delete to authenticated using (public.dn_is_member(org_id));
