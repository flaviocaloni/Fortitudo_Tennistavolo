-- Test della migrazione 0074 (dopo la 0074, nel SQL Editor). Ogni blocco chiude con ROLLBACK.

-- Blocco 1 — anon: atteso ERRORE "permission denied for function get_team_players_with_profiles"
begin;
set local role anon;
select public.get_team_players_with_profiles((select id from public.championship_teams limit 1));
rollback;

-- Blocco 2 — utente autenticato (amatore): atteso OK, elenco giocatori in JSON
begin;
select set_config('test.team', (select id::text from public.championship_teams limit 1), true);
select set_config('request.jwt.claims',
  json_build_object('sub', (select id from public.profiles where role = 'amatore' limit 1), 'role', 'authenticated')::text, true);
set local role authenticated;
select public.get_team_players_with_profiles(current_setting('test.team')::uuid);
rollback;

-- Blocco 3 — utente autenticato (agonista) sulle presenze di una partita: atteso OK
begin;
select set_config('test.match', (select id::text from public.championship_matches order by scheduled_start_at desc limit 1), true);
select set_config('request.jwt.claims',
  json_build_object('sub', (select id from public.profiles where role = 'agonista' limit 1), 'role', 'authenticated')::text, true);
set local role authenticated;
select public.get_match_attendances_with_profiles(current_setting('test.match')::uuid);
rollback;
