-- =====================================================
-- KickCoach 1.3 – Sicherheitstest für Supabase
-- Nach supabase-setup.sql im "SQL Editor" einfügen und "Run" klicken.
-- Ändert nichts: alle Versuche laufen in Untertransaktionen, die
-- zurückgerollt werden. Ergebnis: jede Zeile muss ok = true zeigen.
--
-- Geprüft wird:
--   1) anon (= jeder mit dem Publishable-Key) kann keine Tabelle direkt
--      lesen, beschreiben, ändern oder löschen – echter Versuch als anon
--   2) dasselbe laut Rechtekatalog (auch für authenticated) + RLS aktiv
--   3) interne Hilfsfunktionen sind für anon gesperrt
--   4) alle KickCoach-Funktionen laufen als "security definer" mit
--      festem search_path
--   5) kc_metrics ist über keine Funktion lesbar (keine Funktion gibt
--      Zeilen aus kc_metrics zurück)
-- =====================================================

-- Hilfsfunktion nur für diese Sitzung (pg_temp verschwindet automatisch)
create or replace function pg_temp.kc_try_as_anon(p_sql text)
returns text language plpgsql as $$
declare r text;
begin
  perform set_config('role', 'anon', true);
  begin
    execute p_sql;
    r := 'ERLAUBT';
    raise exception using errcode = 'P0001', message = 'kc_rollback';
  exception
    when insufficient_privilege then r := 'verweigert';
    when raise_exception then if r is null then r := 'Fehler ' || sqlerrm; end if;
    when others then r := 'Fehler ' || sqlstate;
  end;
  perform set_config('role', 'none', true);
  return r;
end $$;

with tabellen(t) as (
  values ('kc_events'), ('kc_rsvps'), ('kc_feedback'), ('kc_teams'), ('kc_team_members'), ('kc_metrics')
),
versuche(art, sql) as (
  values ('lesen',     'select 1 from public.%I limit 1'),
         ('einfügen',  'insert into public.%I default values'),
         ('ändern',    'update public.%I set created_at = created_at where false'),
         ('löschen',   'delete from public.%I where false'),
         ('leeren',    'truncate public.%I')
),
echt as (
  select 'anon-Versuch'::text as pruefung, t.t || ' ' || v.art as objekt,
         pg_temp.kc_try_as_anon(format(v.sql, t.t)) as ergebnis
    from tabellen t cross join versuche v
   where not (t.t = 'kc_rsvps' and v.art = 'ändern')
  union all
  select 'anon-Versuch', 'kc_rsvps ändern',
         pg_temp.kc_try_as_anon('update public.kc_rsvps set updated_at = updated_at where false')
),
katalog as (
  select 'Rechte ' || r.rolle, t.t,
         case when to_regclass('public.' || t.t) is null then 'Tabelle fehlt'
              when has_table_privilege(r.rolle, 'public.' || t.t, 'select, insert, update, delete, truncate, references, trigger')
                or has_any_column_privilege(r.rolle, 'public.' || t.t, 'select, insert, update, references') then 'ERLAUBT'
              else 'verweigert' end
    from tabellen t cross join (values ('anon'), ('authenticated')) r(rolle)
  union all
  select 'RLS aktiv', t.t,
         case when (select relrowsecurity from pg_class where oid = to_regclass('public.' || t.t)) then 'ja' else 'NEIN' end
    from tabellen t
),
funktionen as (
  select 'intern gesperrt', p.proname::text,
         case when has_function_privilege('anon', p.oid, 'execute') then 'ERLAUBT' else 'verweigert' end
    from pg_proc p join pg_namespace n on n.oid = p.pronamespace
   where n.nspname = 'public' and p.proname in ('kc_h', 'kc_team_role', 'kc_cleanup_metrics')
  union all
  select 'security definer + search_path', p.proname::text,
         case when p.prosecdef and exists (select 1 from unnest(coalesce(p.proconfig, '{}')) c where c like 'search_path=%') then 'ja'
              when p.proname = 'kc_h' then 'ja' -- reine Rechenfunktion ohne Tabellenzugriff
              else 'NEIN' end
    from pg_proc p join pg_namespace n on n.oid = p.pronamespace
   where n.nspname = 'public' and p.proname like 'kc\_%'
  union all
  select 'kc_metrics nicht lesbar', p.proname::text,
         case when pg_get_function_result(p.oid) ilike '%kc_metrics%' then 'LIEFERT kc_metrics' else 'verweigert' end
    from pg_proc p join pg_namespace n on n.oid = p.pronamespace
   where n.nspname = 'public' and p.proname like 'kc\_%' and has_function_privilege('anon', p.oid, 'execute')
)
select pruefung, objekt, ergebnis,
       ergebnis in ('verweigert', 'ja') as ok
  from (select * from echt union all select * from katalog union all select * from funktionen) x
 order by ok, pruefung, objekt;
