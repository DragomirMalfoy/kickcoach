-- =====================================================
-- KickCoach 1.4 – Supabase Setup (gegenüber 1.3 unverändert)
-- Einmal im Supabase "SQL Editor" einfügen und "Run" klicken.
-- Kann gefahrlos erneut ausgeführt werden (z. B. bei einem Update).
--
-- Wofür: 1) Eltern-Zu-/Absagen per Link  2) Trainerteam (Co-Trainer)
--        3) Pilot-Feedback direkt ans KickCoach-Team
--        4) pseudonyme Nutzungskennzahlen (nur mit Einwilligung, ab 1.3)
--
-- Sicherheitsmodell:
--   * Tabellen haben RLS aktiv und KEINE Policies -> kein direkter Zugriff
--   * Zugriff nur über die Funktionen unten (security definer)
--   * Termine können nur mit dem geheimen edit_key des Trainers
--     geändert/gelöscht und Rückmeldungen nur damit gelesen werden
--   * Eltern sehen nur den Termin + Vorname/Initiale, nie andere Antworten
--   * Termine werden 14 Tage nach dem Datum automatisch gelöscht
--   * Trainerteam-Daten liegen nur Ende-zu-Ende-verschlüsselt auf dem
--     Server (unlesbar ohne Schlüssel aus dem Einladungslink)
--   * Feedback, Fehlermeldungen und Nutzungskennzahlen werden nach
--     12 Monaten gelöscht (ab 1.3)
--   * Alle Funktionen prüfen Typen, Längen und Größen; Obergrenzen pro
--     Stunde und insgesamt schützen vor Massenanfragen (ab 1.3)
--
-- Prüfen: danach supabase-test.sql ausführen – jede Zeile muss ok = true zeigen.
-- =====================================================

create table if not exists public.kc_events (
  id          uuid primary key,
  edit_key    text not null,
  data        jsonb not null,
  event_date  date not null,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

create table if not exists public.kc_rsvps (
  event_id   uuid not null references public.kc_events(id) on delete cascade,
  player_id  text not null,
  status     text not null check (status in ('yes','no')),
  note       text check (char_length(note) <= 200),
  updated_at timestamptz not null default now(),
  primary key (event_id, player_id)
);

alter table public.kc_events enable row level security;
alter table public.kc_rsvps  enable row level security;
revoke all on public.kc_events from anon, authenticated;
revoke all on public.kc_rsvps  from anon, authenticated;

-- Pilot-Feedback der Trainer (Lesen nur im Supabase-Dashboard: Table Editor -> kc_feedback)
create table if not exists public.kc_feedback (
  id         text primary key,
  data       jsonb not null,
  created_at timestamptz not null default now()
);
alter table public.kc_feedback enable row level security;
revoke all on public.kc_feedback from anon, authenticated;

-- Verbindungstest
create or replace function public.kc_ping()
returns text language sql security definer set search_path = public
as $$ select 'ok'::text $$;

-- Trainer: Termin veröffentlichen / aktualisieren
create or replace function public.kc_publish_event(p_id uuid, p_key text, p_data jsonb)
returns void language plpgsql security definer set search_path = public
as $$
declare v_date date;
begin
  if p_key is null or char_length(p_key) < 20 then raise exception 'Ungültiger Schlüssel'; end if;
  if pg_column_size(p_data) > 40000 then raise exception 'Termin zu groß'; end if;
  v_date := coalesce((p_data->>'date')::date, current_date);
  -- abgelaufene Termine aufräumen
  delete from kc_events where event_date < current_date - 14;
  if not exists (select 1 from kc_events where id = p_id) and (select count(*) from kc_events) >= 20000 then
    raise exception 'Server-Limit erreicht – bitte KickCoach-Admin informieren';
  end if;
  insert into kc_events(id, edit_key, data, event_date) values (p_id, p_key, p_data, v_date)
  on conflict (id) do update set data = excluded.data, event_date = excluded.event_date, updated_at = now()
    where kc_events.edit_key = p_key;
  if not found then raise exception 'Keine Berechtigung'; end if;
end $$;

-- Eltern: Termin lesen (ohne Schlüssel, ohne Antworten anderer)
create or replace function public.kc_get_event(p_id uuid)
returns jsonb language sql security definer set search_path = public
as $$
  select data from kc_events where id = p_id and event_date >= current_date - 14
$$;

-- Eltern: Zu-/Absage senden
create or replace function public.kc_submit_rsvp(p_event uuid, p_player text, p_status text, p_note text default '')
returns void language plpgsql security definer set search_path = public
as $$
declare v_data jsonb;
begin
  select data into v_data from kc_events where id = p_event and event_date >= current_date - 1;
  if v_data is null then raise exception 'Der Termin ist nicht mehr verfügbar'; end if;
  if p_status not in ('yes','no') then raise exception 'Ungültige Antwort'; end if;
  if not exists (select 1 from jsonb_array_elements(v_data->'roster') r where r->>'id' = p_player) then
    raise exception 'Kind nicht gefunden'; end if;
  insert into kc_rsvps(event_id, player_id, status, note, updated_at)
  values (p_event, p_player, p_status, left(coalesce(p_note,''), 200), now())
  on conflict (event_id, player_id) do update set status = excluded.status, note = excluded.note, updated_at = now();
end $$;

-- Trainer: Rückmeldungen lesen
create or replace function public.kc_get_rsvps(p_id uuid, p_key text)
returns setof public.kc_rsvps language sql security definer set search_path = public
as $$
  select r.* from kc_rsvps r join kc_events e on e.id = r.event_id
  where e.id = p_id and e.edit_key = p_key
$$;

-- Trainer: Feedback senden (nur schreiben, niemals lesen)
create or replace function public.kc_submit_feedback(p_data jsonb)
returns void language plpgsql security definer set search_path = public
as $$
begin
  if p_data is null or coalesce(p_data->>'id','') = '' then raise exception 'Ungültiges Feedback'; end if;
  if char_length(coalesce(p_data->>'text','')) < 1 or pg_column_size(p_data) > 6000 then raise exception 'Feedback leer oder zu lang'; end if;
  insert into kc_feedback(id, data) values (left(p_data->>'id', 40), p_data) on conflict (id) do nothing;
end $$;

-- Trainer: Termin löschen
create or replace function public.kc_delete_event(p_id uuid, p_key text)
returns void language sql security definer set search_path = public
as $$ delete from kc_events where id = p_id and edit_key = p_key $$;

revoke all on function public.kc_ping() from public;
revoke all on function public.kc_publish_event(uuid, text, jsonb) from public;
revoke all on function public.kc_get_event(uuid) from public;
revoke all on function public.kc_submit_rsvp(uuid, text, text, text) from public;
revoke all on function public.kc_get_rsvps(uuid, text) from public;
revoke all on function public.kc_delete_event(uuid, text) from public;
revoke all on function public.kc_submit_feedback(jsonb) from public;
grant execute on function public.kc_ping() to anon, authenticated;
grant execute on function public.kc_publish_event(uuid, text, jsonb) to anon, authenticated;
grant execute on function public.kc_get_event(uuid) to anon, authenticated;
grant execute on function public.kc_submit_rsvp(uuid, text, text, text) to anon, authenticated;
grant execute on function public.kc_get_rsvps(uuid, text) to anon, authenticated;
grant execute on function public.kc_delete_event(uuid, text) to anon, authenticated;
grant execute on function public.kc_submit_feedback(jsonb) to anon, authenticated;

-- =====================================================
-- TRAINERTEAM (Co-Trainer)
--   * Der Server speichert pro Team nur einen verschlüsselten Datenblock.
--     Der Schlüssel steckt nur im Einladungslink (#-Teil) und auf den Handys.
--   * Zugriff nur mit Team-Schlüssel (Cheftrainer) oder Mitglieds-Schlüssel
--     (Co-Trainer); Schlüssel werden nur als SHA-256-Hash gespeichert.
--   * Max. 2 Co-Trainer pro Team, Einladungen gelten 14 Tage.
--   * Teams ohne Änderung seit 180 Tagen werden automatisch gelöscht.
-- =====================================================
create table if not exists public.kc_teams (
  id          uuid primary key,
  owner_hash  text not null,
  blob        text not null,
  rev         integer not null default 1,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);
create table if not exists public.kc_team_members (
  team_id    uuid not null references public.kc_teams(id) on delete cascade,
  id         text not null,
  key_hash   text not null unique,
  name       text check (char_length(name) <= 40),
  created_at timestamptz not null default now(),
  joined_at  timestamptz,
  seen_at    timestamptz,
  primary key (team_id, id)
);
alter table public.kc_teams        enable row level security;
alter table public.kc_team_members enable row level security;
revoke all on public.kc_teams        from anon, authenticated;
revoke all on public.kc_team_members from anon, authenticated;

-- interne Helfer (nicht von außen aufrufbar)
create or replace function public.kc_h(p text)
returns text language sql immutable set search_path = public
as $$ select encode(sha256(convert_to(coalesce(p, ''), 'UTF8')), 'hex') $$;

create or replace function public.kc_team_role(p_id uuid, p_key text)
returns text language sql stable security definer set search_path = public
as $$
  select case
    when exists (select 1 from kc_teams where id = p_id and owner_hash = kc_h(p_key)) then 'owner'
    when exists (select 1 from kc_team_members where team_id = p_id and key_hash = kc_h(p_key) and joined_at is not null) then 'co'
  end
$$;

-- Cheftrainer: Trainerteam anlegen
create or replace function public.kc_team_create(p_id uuid, p_key text, p_blob text)
returns integer language plpgsql security definer set search_path = public
as $$
declare v_rev integer;
begin
  if p_key is null or char_length(p_key) < 20 then raise exception 'Ungültiger Schlüssel'; end if;
  if p_blob is null or char_length(p_blob) < 10 or char_length(p_blob) > 3000000 then raise exception 'Teamdaten ungültig oder zu groß'; end if;
  delete from kc_teams where updated_at < now() - interval '180 days';
  if not exists (select 1 from kc_teams where id = p_id) and (select count(*) from kc_teams) >= 300 then
    raise exception 'Server-Limit erreicht – bitte KickCoach-Admin informieren';
  end if;
  insert into kc_teams(id, owner_hash, blob) values (p_id, kc_h(p_key), p_blob) on conflict (id) do nothing;
  select rev into v_rev from kc_teams where id = p_id and owner_hash = kc_h(p_key);
  if v_rev is null then raise exception 'Keine Berechtigung'; end if;
  return v_rev;
end $$;

-- Cheftrainer + Co-Trainer: Stand abholen (Datenblock nur, wenn sich etwas geändert hat)
create or replace function public.kc_team_get(p_id uuid, p_key text, p_rev integer default 0)
returns jsonb language plpgsql security definer set search_path = public
as $$
declare v_role text; v_t public.kc_teams%rowtype;
begin
  v_role := kc_team_role(p_id, p_key);
  if v_role is null then raise exception 'Kein Zugriff (mehr) auf dieses Team'; end if;
  select * into v_t from kc_teams where id = p_id;
  if v_role = 'co' then
    update kc_team_members set seen_at = now()
     where team_id = p_id and key_hash = kc_h(p_key) and (seen_at is null or seen_at < now() - interval '10 minutes');
  end if;
  return jsonb_build_object(
    'rev', v_t.rev, 'role', v_role,
    'me', (select m.id from kc_team_members m where m.team_id = p_id and m.key_hash = kc_h(p_key)),
    'blob', case when v_t.rev = coalesce(p_rev, 0) then null else v_t.blob end,
    'members', coalesce((select jsonb_agg(jsonb_build_object('id', m.id, 'name', m.name, 'created', m.created_at, 'joined', m.joined_at, 'seen', m.seen_at) order by m.created_at)
                 from kc_team_members m
                where m.team_id = p_id and (m.joined_at is not null or m.created_at > now() - interval '14 days')), '[]'::jsonb));
end $$;

-- Cheftrainer + Co-Trainer: Änderungen speichern (mit Versionsprüfung)
create or replace function public.kc_team_put(p_id uuid, p_key text, p_blob text, p_rev integer)
returns integer language plpgsql security definer set search_path = public
as $$
declare v_rev integer;
begin
  if kc_team_role(p_id, p_key) is null then raise exception 'Kein Zugriff (mehr) auf dieses Team'; end if;
  if p_blob is null or char_length(p_blob) < 10 or char_length(p_blob) > 3000000 then raise exception 'Teamdaten ungültig oder zu groß'; end if;
  update kc_teams set blob = p_blob, rev = rev + 1, updated_at = now()
   where id = p_id and rev = p_rev returning rev into v_rev;
  if v_rev is null then raise exception 'KC_CONFLICT'; end if;
  return v_rev;
end $$;

-- Cheftrainer: Co-Trainer einladen (max. 2 inkl. offener Einladungen)
create or replace function public.kc_team_invite(p_id uuid, p_key text, p_member text, p_member_key text)
returns void language plpgsql security definer set search_path = public
as $$
begin
  if kc_team_role(p_id, p_key) is distinct from 'owner' then raise exception 'Nur der Cheftrainer kann einladen'; end if;
  if p_member is null or char_length(p_member) not between 4 and 40 then raise exception 'Ungültige Einladung'; end if;
  if p_member_key is null or char_length(p_member_key) < 20 then raise exception 'Ungültiger Schlüssel'; end if;
  delete from kc_team_members where team_id = p_id and joined_at is null and created_at < now() - interval '14 days';
  if (select count(*) from kc_team_members where team_id = p_id) >= 2 then raise exception 'Maximal 2 Co-Trainer pro Team'; end if;
  insert into kc_team_members(team_id, id, key_hash) values (p_id, p_member, kc_h(p_member_key));
end $$;

-- Co-Trainer: Einladung annehmen (oder Namen aktualisieren)
create or replace function public.kc_team_join(p_id uuid, p_member_key text, p_name text)
returns void language plpgsql security definer set search_path = public
as $$
begin
  update kc_team_members
     set name = coalesce(left(nullif(btrim(p_name), ''), 40), name),
         joined_at = coalesce(joined_at, now()), seen_at = now()
   where team_id = p_id and key_hash = kc_h(p_member_key)
     and (joined_at is not null or created_at > now() - interval '14 days');
  if not found then raise exception 'Einladung ungültig oder abgelaufen'; end if;
end $$;

-- Cheftrainer: Co-Trainer entfernen / Einladung zurückziehen
create or replace function public.kc_team_remove(p_id uuid, p_key text, p_member text)
returns void language plpgsql security definer set search_path = public
as $$
begin
  if kc_team_role(p_id, p_key) is distinct from 'owner' then raise exception 'Keine Berechtigung'; end if;
  delete from kc_team_members where team_id = p_id and id = p_member;
end $$;

-- Co-Trainer: Team verlassen
create or replace function public.kc_team_leave(p_id uuid, p_member_key text)
returns void language sql security definer set search_path = public
as $$ delete from kc_team_members where team_id = p_id and key_hash = kc_h(p_member_key) $$;

-- Cheftrainer: Trainerteam auflösen (löscht die Online-Daten sofort)
create or replace function public.kc_team_delete(p_id uuid, p_key text)
returns void language sql security definer set search_path = public
as $$ delete from kc_teams where id = p_id and owner_hash = kc_h(p_key) $$;

revoke all on function public.kc_h(text) from public, anon, authenticated;
revoke all on function public.kc_team_role(uuid, text) from public, anon, authenticated;
revoke all on function public.kc_team_create(uuid, text, text) from public;
revoke all on function public.kc_team_get(uuid, text, integer) from public;
revoke all on function public.kc_team_put(uuid, text, text, integer) from public;
revoke all on function public.kc_team_invite(uuid, text, text, text) from public;
revoke all on function public.kc_team_join(uuid, text, text) from public;
revoke all on function public.kc_team_remove(uuid, text, text) from public;
revoke all on function public.kc_team_leave(uuid, text) from public;
revoke all on function public.kc_team_delete(uuid, text) from public;
grant execute on function public.kc_team_create(uuid, text, text) to anon, authenticated;
grant execute on function public.kc_team_get(uuid, text, integer) to anon, authenticated;
grant execute on function public.kc_team_put(uuid, text, text, integer) to anon, authenticated;
grant execute on function public.kc_team_invite(uuid, text, text, text) to anon, authenticated;
grant execute on function public.kc_team_join(uuid, text, text) to anon, authenticated;
grant execute on function public.kc_team_remove(uuid, text, text) to anon, authenticated;
grant execute on function public.kc_team_leave(uuid, text) to anon, authenticated;
grant execute on function public.kc_team_delete(uuid, text) to anon, authenticated;


-- =====================================================
-- Ergänzungen 1.3 (idempotent – kann gefahrlos erneut ausgeführt werden)
--   * Härtung: Typ-, Längen- und Größenprüfung in allen Funktionen,
--     Obergrenzen gegen Massenanfragen (pro Stunde und insgesamt)
--   * Feedback/Fehlermeldungen: Kennung der Installation, Löschung nach 12 Monaten
--   * Eltern: eigene Antwort löschen (gleiche Prüfung wie beim Senden)
--   * Trainer: Antworten eines gelöschten Kindes + Eintrag in der Eltern-Liste löschen
--   * "Alle Daten löschen": Feedback und Kennzahlen dieser Installation löschen
--   * Pseudonyme Nutzungskennzahlen (nur mit Einwilligung in der App):
--     Wochenwerte pro zufälliger Installations-ID, nur schreiben/löschen,
--     für anon nicht lesbar, Löschung nach 12 Monaten
-- =====================================================
alter table public.kc_feedback add column if not exists inst text;
create index if not exists kc_feedback_inst_idx on public.kc_feedback(inst);
create index if not exists kc_feedback_created_idx on public.kc_feedback(created_at);
create index if not exists kc_events_created_idx on public.kc_events(created_at);
create index if not exists kc_events_date_idx on public.kc_events(event_date);
create index if not exists kc_teams_created_idx on public.kc_teams(created_at);

-- Pseudonyme Nutzungskennzahlen (Lesen nur im Supabase-Dashboard: Table Editor -> kc_metrics)
create table if not exists public.kc_metrics (
  inst       text not null check (char_length(inst) between 20 and 64),
  week       text not null check (week ~ '^[0-9]{4}-W[0-9]{2}$'),
  data       jsonb not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  primary key (inst, week)
);
create index if not exists kc_metrics_created_idx on public.kc_metrics(created_at);
alter table public.kc_metrics enable row level security;
revoke all on public.kc_metrics from anon, authenticated;

-- intern: Kennzahlen aufräumen (alle älter als 12 Monate bzw. eine Installation)
create or replace function public.kc_cleanup_metrics(p_inst text default null)
returns void language plpgsql security definer set search_path = public
as $$
begin
  if p_inst is null then delete from kc_metrics where created_at < now() - interval '12 months';
  else delete from kc_metrics where inst = p_inst; end if;
end $$;

-- Trainer: Termin veröffentlichen/ändern – ab 1.3 mit Typ-, Längen- und Mengenprüfung
create or replace function public.kc_publish_event(p_id uuid, p_key text, p_data jsonb)
returns void language plpgsql security definer set search_path = public
as $$
declare v_date date;
begin
  if p_id is null then raise exception 'Ungültiger Termin'; end if;
  if p_key is null or char_length(p_key) not between 20 and 128 then raise exception 'Ungültiger Schlüssel'; end if;
  if p_data is null or jsonb_typeof(p_data) <> 'object' then raise exception 'Ungültige Termindaten'; end if;
  if pg_column_size(p_data) > 40000 then raise exception 'Termin zu groß'; end if;
  -- nur bekannte Felder
  if exists (select 1 from jsonb_object_keys(p_data) k
              where k not in ('team','club','crest','kind','title','date','time','location','notes','roster','optOut','cancelled')) then
    raise exception 'Unbekannte Termindaten'; end if;
  -- Datum: JJJJ-MM-TT, höchstens 14 Tage zurück und gut ein Jahr voraus
  if coalesce(p_data->>'date', '') !~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}$' then raise exception 'Ungültiges Datum'; end if;
  begin v_date := (p_data->>'date')::date; exception when others then raise exception 'Ungültiges Datum'; end;
  if v_date < current_date - 14 or v_date > current_date + 400 then raise exception 'Datum außerhalb des erlaubten Bereichs'; end if;
  -- Textfelder: Zeichenketten mit Längenlimit
  if exists (select 1 from (values ('team',80),('club',80),('kind',20),('title',120),('time',5),('location',200),('notes',1000),('crest',20000)) f(k, n)
              where p_data ? f.k and (jsonb_typeof(p_data->f.k) <> 'string' or char_length(p_data->>f.k) > f.n)) then
    raise exception 'Termindaten ungültig oder zu lang'; end if;
  if coalesce(p_data->>'crest', '') <> '' and p_data->>'crest' !~ '^data:image/(png|jpeg|webp);base64,[A-Za-z0-9+/=]+$' then
    raise exception 'Ungültiges Wappen'; end if;
  if p_data ? 'optOut' and jsonb_typeof(p_data->'optOut') <> 'boolean' then raise exception 'Ungültige Termindaten'; end if;
  if p_data ? 'cancelled' and (jsonb_typeof(p_data->'cancelled') <> 'object'
      or exists (select 1 from jsonb_object_keys(p_data->'cancelled') k where k <> 'reason')
      or coalesce(jsonb_typeof(p_data->'cancelled'->'reason'), 'string') <> 'string'
      or char_length(coalesce(p_data->'cancelled'->>'reason', '')) > 100) then
    raise exception 'Ungültige Absage'; end if;
  -- Kader: Liste mit höchstens 80 Einträgen { id, label } (Vorname + Initiale)
  if p_data ? 'roster' then
    if jsonb_typeof(p_data->'roster') <> 'array' or jsonb_array_length(p_data->'roster') > 80 then raise exception 'Ungültiger Kader'; end if;
    if exists (select 1 from jsonb_array_elements(p_data->'roster') r
                where jsonb_typeof(r) <> 'object'
                   or exists (select 1 from jsonb_object_keys(r) k where k not in ('id','label'))
                   or jsonb_typeof(r->'id') is distinct from 'string' or char_length(r->>'id') not between 1 and 80
                   or (r ? 'label' and (jsonb_typeof(r->'label') <> 'string' or char_length(r->>'label') > 40))) then
      raise exception 'Ungültiger Kader'; end if;
  end if;
  -- abgelaufene Termine aufräumen
  delete from kc_events where event_date < current_date - 14;
  if not exists (select 1 from kc_events where id = p_id) then
    if (select count(*) from kc_events) >= 20000
       or (select coalesce(sum(pg_column_size(data)), 0) from kc_events) > 100000000 then
      raise exception 'Server-Limit erreicht – bitte KickCoach-Admin informieren'; end if;
    if (select count(*) from kc_events where created_at > now() - interval '1 hour') >= 1000 then
      raise exception 'Zu viele Anfragen – bitte später erneut versuchen'; end if;
  end if;
  insert into kc_events(id, edit_key, data, event_date) values (p_id, p_key, p_data, v_date)
  on conflict (id) do update set data = excluded.data, event_date = excluded.event_date, updated_at = now()
    where kc_events.edit_key = p_key;
  if not found then raise exception 'Keine Berechtigung'; end if;
end $$;

-- Eltern: Zu-/Absage senden – ab 1.3 mit Längenprüfung
create or replace function public.kc_submit_rsvp(p_event uuid, p_player text, p_status text, p_note text default '')
returns void language plpgsql security definer set search_path = public
as $$
declare v_data jsonb;
begin
  if p_player is null or char_length(p_player) not between 1 and 80 then raise exception 'Kind nicht gefunden'; end if;
  if p_status is null or p_status not in ('yes','no') then raise exception 'Ungültige Antwort'; end if;
  if char_length(coalesce(p_note, '')) > 2000 then raise exception 'Notiz zu lang'; end if;
  select data into v_data from kc_events where id = p_event and event_date >= current_date - 1;
  if v_data is null then raise exception 'Der Termin ist nicht mehr verfügbar'; end if;
  if not exists (select 1 from jsonb_array_elements(coalesce(v_data->'roster', '[]'::jsonb)) r where r->>'id' = p_player) then
    raise exception 'Kind nicht gefunden'; end if;
  insert into kc_rsvps(event_id, player_id, status, note, updated_at)
  values (p_event, p_player, p_status, left(coalesce(p_note, ''), 200), now())
  on conflict (event_id, player_id) do update set status = excluded.status, note = excluded.note, updated_at = now();
end $$;

-- Trainer: Feedback senden (nur schreiben, niemals lesen) – ab 1.3 mit Installations-Kennung,
-- Feldprüfung, Obergrenzen und 12-Monats-Löschung
create or replace function public.kc_submit_feedback(p_data jsonb)
returns void language plpgsql security definer set search_path = public
as $$
declare v_inst text;
begin
  if p_data is null or jsonb_typeof(p_data) <> 'object' then raise exception 'Ungültiges Feedback'; end if;
  if pg_column_size(p_data) > 6000 then raise exception 'Feedback zu lang'; end if;
  if coalesce(p_data->>'id', '') !~ '^[A-Za-z0-9_-]{4,40}$' then raise exception 'Ungültiges Feedback'; end if;
  if jsonb_typeof(p_data->'text') is distinct from 'string' or char_length(p_data->>'text') not between 1 and 3000 then raise exception 'Feedback leer oder zu lang'; end if;
  if coalesce(p_data->>'kind', 'idee') not in ('idee','problem','lob','fehler') then raise exception 'Ungültiges Feedback'; end if;
  if exists (select 1 from jsonb_object_keys(p_data) k
              where k not in ('id','at','screen','kind','text','device','app','age','coach','team','inst','errors')) then
    raise exception 'Unbekannte Feedback-Daten'; end if;
  if p_data ? 'errors' and (jsonb_typeof(p_data->'errors') <> 'array' or jsonb_array_length(p_data->'errors') > 20) then
    raise exception 'Ungültiges Feedback'; end if;
  v_inst := nullif(left(coalesce(p_data->>'inst', ''), 64), '');
  -- alte Einträge aufräumen (Feedback inkl. Fehlermeldungen, Nutzungskennzahlen)
  delete from kc_feedback where created_at < now() - interval '12 months';
  perform kc_cleanup_metrics(null);
  if exists (select 1 from kc_feedback where id = left(p_data->>'id', 40)) then return; end if;
  if (select count(*) from kc_feedback) >= 10000 then raise exception 'Server-Limit erreicht – bitte KickCoach-Admin informieren'; end if;
  if (select count(*) from kc_feedback where created_at > now() - interval '1 hour') >= 300
     or (v_inst is not null and (select count(*) from kc_feedback where inst = v_inst and created_at > now() - interval '1 day') >= 30) then
    raise exception 'Zu viele Anfragen – bitte später erneut versuchen'; end if;
  insert into kc_feedback(id, data, inst) values (left(p_data->>'id', 40), p_data, v_inst)
  on conflict (id) do nothing;
end $$;

-- Eltern: eigene Antwort löschen (gleiche Prüfung wie kc_submit_rsvp)
create or replace function public.kc_delete_rsvp(p_event uuid, p_player text)
returns void language plpgsql security definer set search_path = public
as $$
declare v_data jsonb;
begin
  if p_player is null or char_length(p_player) not between 1 and 80 then raise exception 'Kind nicht gefunden'; end if;
  select data into v_data from kc_events where id = p_event and event_date >= current_date - 1;
  if v_data is null then raise exception 'Der Termin ist nicht mehr verfügbar'; end if;
  if not exists (select 1 from jsonb_array_elements(coalesce(v_data->'roster', '[]'::jsonb)) r where r->>'id' = p_player) then
    raise exception 'Kind nicht gefunden'; end if;
  delete from kc_rsvps where event_id = p_event and player_id = p_player;
end $$;

-- Trainer: Kind vollständig löschen – Antworten und Eintrag in der Eltern-Liste eines geteilten Termins
create or replace function public.kc_delete_player_rsvps(p_id uuid, p_key text, p_player text)
returns void language plpgsql security definer set search_path = public
as $$
begin
  if p_key is null or char_length(p_key) not between 20 and 128 then raise exception 'Ungültiger Schlüssel'; end if;
  if p_player is null or char_length(p_player) not between 1 and 80 then raise exception 'Ungültiges Kind'; end if;
  if not exists (select 1 from kc_events where id = p_id) then return; end if; -- bereits abgelaufen/gelöscht
  if not exists (select 1 from kc_events where id = p_id and edit_key = p_key) then raise exception 'Keine Berechtigung'; end if;
  delete from kc_rsvps where event_id = p_id and player_id = p_player;
  update kc_events
     set data = jsonb_set(data, '{roster}', coalesce((select jsonb_agg(r) from jsonb_array_elements(coalesce(data->'roster', '[]'::jsonb)) r where r->>'id' is distinct from p_player), '[]'::jsonb)),
         updated_at = now()
   where id = p_id and edit_key = p_key;
end $$;

-- "Alle Daten löschen": Feedback (inkl. Fehlermeldungen) und Nutzungskennzahlen dieser Installation entfernen
create or replace function public.kc_delete_installation(p_inst text, p_ids text[] default '{}')
returns integer language plpgsql security definer set search_path = public
as $$
declare n integer := 0; m integer := 0;
begin
  if coalesce(cardinality(p_ids), 0) > 200 then raise exception 'Zu viele Einträge'; end if;
  if exists (select 1 from unnest(coalesce(p_ids, '{}')) x where char_length(x) > 40) then raise exception 'Ungültige Einträge'; end if;
  if p_inst is not null and char_length(p_inst) between 20 and 64 then
    delete from kc_feedback where inst = p_inst or data->>'inst' = p_inst;
    get diagnostics n = row_count;
    perform kc_cleanup_metrics(p_inst);
  end if;
  -- ältere Einträge (vor 1.3, ohne Kennung) über ihre IDs
  if coalesce(cardinality(p_ids), 0) > 0 then
    delete from kc_feedback where inst is null and (data->>'inst') is null and id = any(p_ids);
    get diagnostics m = row_count;
  end if;
  return n + m;
end $$;

-- Trainerteam: Längen-, Format- und Speicherprüfung (Datenblock muss verschlüsselt aussehen: k1.<art>.<iv>.<daten>)
create or replace function public.kc_team_create(p_id uuid, p_key text, p_blob text)
returns integer language plpgsql security definer set search_path = public
as $$
declare v_rev integer;
begin
  if p_id is null then raise exception 'Ungültiges Team'; end if;
  if p_key is null or char_length(p_key) not between 20 and 128 then raise exception 'Ungültiger Schlüssel'; end if;
  if p_blob is null or char_length(p_blob) not between 10 and 3000000 then raise exception 'Teamdaten ungültig oder zu groß'; end if;
  if p_blob !~ '^k[0-9]+\.[a-z]+\.[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+$' then raise exception 'Teamdaten nicht verschlüsselt'; end if;
  delete from kc_teams where updated_at < now() - interval '180 days';
  if not exists (select 1 from kc_teams where id = p_id) then
    if (select count(*) from kc_teams) >= 300
       or (select coalesce(sum(pg_column_size(blob)), 0) from kc_teams) + char_length(p_blob) > 200000000 then
      raise exception 'Server-Limit erreicht – bitte KickCoach-Admin informieren'; end if;
    if (select count(*) from kc_teams where created_at > now() - interval '1 hour') >= 30 then
      raise exception 'Zu viele Anfragen – bitte später erneut versuchen'; end if;
  end if;
  insert into kc_teams(id, owner_hash, blob) values (p_id, kc_h(p_key), p_blob) on conflict (id) do nothing;
  select rev into v_rev from kc_teams where id = p_id and owner_hash = kc_h(p_key);
  if v_rev is null then raise exception 'Keine Berechtigung'; end if;
  return v_rev;
end $$;

create or replace function public.kc_team_put(p_id uuid, p_key text, p_blob text, p_rev integer)
returns integer language plpgsql security definer set search_path = public
as $$
declare v_rev integer;
begin
  if p_key is null or char_length(p_key) not between 20 and 128 then raise exception 'Ungültiger Schlüssel'; end if;
  if kc_team_role(p_id, p_key) is null then raise exception 'Kein Zugriff (mehr) auf dieses Team'; end if;
  if p_blob is null or char_length(p_blob) not between 10 and 3000000 then raise exception 'Teamdaten ungültig oder zu groß'; end if;
  if p_blob !~ '^k[0-9]+\.[a-z]+\.[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+$' then raise exception 'Teamdaten nicht verschlüsselt'; end if;
  if (select coalesce(sum(pg_column_size(blob)), 0) from kc_teams where id <> p_id) + char_length(p_blob) > 200000000 then
    raise exception 'Server-Limit erreicht – bitte KickCoach-Admin informieren'; end if;
  update kc_teams set blob = p_blob, rev = rev + 1, updated_at = now()
   where id = p_id and rev = p_rev returning rev into v_rev;
  if v_rev is null then raise exception 'KC_CONFLICT'; end if;
  return v_rev;
end $$;

create or replace function public.kc_team_invite(p_id uuid, p_key text, p_member text, p_member_key text)
returns void language plpgsql security definer set search_path = public
as $$
begin
  if p_key is null or char_length(p_key) not between 20 and 128 then raise exception 'Ungültiger Schlüssel'; end if;
  if kc_team_role(p_id, p_key) is distinct from 'owner' then raise exception 'Nur der Cheftrainer kann einladen'; end if;
  if p_member is null or char_length(p_member) not between 4 and 40 or p_member !~ '^[A-Za-z0-9_-]+$' then raise exception 'Ungültige Einladung'; end if;
  if p_member_key is null or char_length(p_member_key) not between 20 and 128 then raise exception 'Ungültiger Schlüssel'; end if;
  delete from kc_team_members where team_id = p_id and joined_at is null and created_at < now() - interval '14 days';
  if (select count(*) from kc_team_members where team_id = p_id) >= 2 then raise exception 'Maximal 2 Co-Trainer pro Team'; end if;
  insert into kc_team_members(team_id, id, key_hash) values (p_id, p_member, kc_h(p_member_key));
end $$;

create or replace function public.kc_team_join(p_id uuid, p_member_key text, p_name text)
returns void language plpgsql security definer set search_path = public
as $$
begin
  if p_member_key is null or char_length(p_member_key) not between 20 and 128 then raise exception 'Einladung ungültig oder abgelaufen'; end if;
  if char_length(coalesce(p_name, '')) > 200 then raise exception 'Name zu lang'; end if;
  update kc_team_members
     set name = coalesce(left(nullif(btrim(regexp_replace(p_name, '[[:cntrl:]]', '', 'g')), ''), 40), name),
         joined_at = coalesce(joined_at, now()), seen_at = now()
   where team_id = p_id and key_hash = kc_h(p_member_key)
     and (joined_at is not null or created_at > now() - interval '14 days');
  if not found then raise exception 'Einladung ungültig oder abgelaufen'; end if;
end $$;

-- Pseudonyme Nutzungskennzahlen speichern (nur mit Einwilligung in der App)
--   * eine Zeile pro Installation und Kalenderwoche (Upsert), nur schreiben – niemals lesen
--   * nur Zahlen, kurze Kennungen (z. B. Version, Altersklasse, Übungs-IDs) und Listen davon – keine Freitexte
--   * höchstens 4000 Bytes, gleiche Woche höchstens einmal pro Stunde, Obergrenzen gegen Massenanfragen
create or replace function public.kc_submit_metrics(p_inst text, p_week text, p_data jsonb)
returns boolean language plpgsql security definer set search_path = public
as $$
declare v_monday date;
begin
  if p_inst is null or p_inst !~ '^[A-Za-z0-9-]{20,64}$' then raise exception 'Ungültige Installation'; end if;
  if p_week is null or p_week !~ '^[0-9]{4}-W[0-9]{2}$' then raise exception 'Ungültige Woche'; end if;
  begin v_monday := to_date(p_week || '-1', 'IYYY-"W"IW-ID'); exception when others then raise exception 'Ungültige Woche'; end;
  if v_monday is null or v_monday < current_date - 91 or v_monday > current_date + 7 then raise exception 'Ungültige Woche'; end if;
  if p_data is null or jsonb_typeof(p_data) <> 'object' then raise exception 'Ungültige Kennzahlen'; end if;
  if pg_column_size(p_data) > 4000 then raise exception 'Kennzahlen zu groß'; end if;
  if (select count(*) from jsonb_object_keys(p_data)) > 60 then raise exception 'Zu viele Kennzahlen'; end if;
  if exists (
    select 1 from jsonb_each(p_data) e
     where e.key !~ '^[a-z][a-z0-9_]{0,23}$'
        or not (case jsonb_typeof(e.value)
                  when 'number' then abs((e.value #>> '{}')::numeric) <= 1000000000
                  when 'string' then (e.value #>> '{}') ~ '^[A-Za-z0-9._-]{0,24}$'
                  when 'array'  then jsonb_array_length(e.value) <= 60
                                     and not exists (select 1 from jsonb_array_elements(e.value) x
                                                      where not (case jsonb_typeof(x)
                                                                   when 'number' then abs((x #>> '{}')::numeric) <= 1000000000
                                                                   when 'string' then (x #>> '{}') ~ '^[A-Za-z0-9._-]{1,24}$'
                                                                   else false end))
                  else false end)) then
    raise exception 'Ungültige Kennzahlen'; end if;
  perform kc_cleanup_metrics(null);
  if exists (select 1 from kc_metrics where inst = p_inst and week = p_week) then
    update kc_metrics set data = p_data, updated_at = now()
     where inst = p_inst and week = p_week and updated_at < now() - interval '1 hour';
    return found;
  end if;
  if (select count(*) from kc_metrics) >= 20000 then raise exception 'Server-Limit erreicht – bitte KickCoach-Admin informieren'; end if;
  if (select count(*) from kc_metrics where created_at > now() - interval '1 hour') >= 500 then
    raise exception 'Zu viele Anfragen – bitte später erneut versuchen'; end if;
  insert into kc_metrics(inst, week, data) values (p_inst, p_week, p_data) on conflict (inst, week) do nothing;
  return true;
end $$;

-- Einwilligung widerrufen: alle Kennzahlen dieser Installation sofort löschen
create or replace function public.kc_delete_metrics(p_inst text)
returns integer language plpgsql security definer set search_path = public
as $$
declare n integer := 0;
begin
  if p_inst is null or p_inst !~ '^[A-Za-z0-9-]{20,64}$' then raise exception 'Ungültige Installation'; end if;
  delete from kc_metrics where inst = p_inst;
  get diagnostics n = row_count;
  return n;
end $$;

revoke all on function public.kc_cleanup_metrics(text) from public, anon, authenticated;
revoke all on function public.kc_publish_event(uuid, text, jsonb) from public;
revoke all on function public.kc_submit_rsvp(uuid, text, text, text) from public;
revoke all on function public.kc_submit_feedback(jsonb) from public;
revoke all on function public.kc_delete_rsvp(uuid, text) from public;
revoke all on function public.kc_delete_player_rsvps(uuid, text, text) from public;
revoke all on function public.kc_delete_installation(text, text[]) from public;
revoke all on function public.kc_team_create(uuid, text, text) from public;
revoke all on function public.kc_team_put(uuid, text, text, integer) from public;
revoke all on function public.kc_team_invite(uuid, text, text, text) from public;
revoke all on function public.kc_team_join(uuid, text, text) from public;
revoke all on function public.kc_submit_metrics(text, text, jsonb) from public;
revoke all on function public.kc_delete_metrics(text) from public;
grant execute on function public.kc_publish_event(uuid, text, jsonb) to anon, authenticated;
grant execute on function public.kc_submit_rsvp(uuid, text, text, text) to anon, authenticated;
grant execute on function public.kc_submit_feedback(jsonb) to anon, authenticated;
grant execute on function public.kc_delete_rsvp(uuid, text) to anon, authenticated;
grant execute on function public.kc_delete_player_rsvps(uuid, text, text) to anon, authenticated;
grant execute on function public.kc_delete_installation(text, text[]) to anon, authenticated;
grant execute on function public.kc_team_create(uuid, text, text) to anon, authenticated;
grant execute on function public.kc_team_put(uuid, text, text, integer) to anon, authenticated;
grant execute on function public.kc_team_invite(uuid, text, text, text) to anon, authenticated;
grant execute on function public.kc_team_join(uuid, text, text) to anon, authenticated;
grant execute on function public.kc_submit_metrics(text, text, jsonb) to anon, authenticated;
grant execute on function public.kc_delete_metrics(text) to anon, authenticated;
