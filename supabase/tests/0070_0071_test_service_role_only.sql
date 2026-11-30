-- Test delle migrazioni 0070 e 0071 (nel SQL Editor, dopo la rispettiva migrazione).
-- Ogni blocco termina con ROLLBACK. Eseguire UN BLOCCO ALLA VOLTA.

-- 0070 — Blocco A: authenticated, atteso ERRORE "permission denied for function auto_book_recurring_slots"
begin;
set local role authenticated;
select public.auto_book_recurring_slots('00000000-0000-0000-0000-000000000000', current_date, current_date);
rollback;

-- 0070 — Blocco B: verifica dei permessi, atteso solo service_role (e il proprietario)
select grantee, privilege_type
from information_schema.routine_privileges
where routine_schema = 'public' and routine_name = 'auto_book_recurring_slots';

-- 0071 — Blocco C: authenticated, atteso ERRORE "permission denied for function refresh_championship_standings"
begin;
set local role authenticated;
select public.refresh_championship_standings('00000000-0000-0000-0000-000000000000');
rollback;

-- 0071 — Blocco D: il trigger del risultato continua a funzionare.
-- Su una partita con risultato, lo si azzera e lo si riscrive come admin:
-- la seconda UPDATE fa scattare trg_refresh_standings_on_result. Atteso: nessun errore.
-- Sostituire <MATCH_ID>.
begin;
select set_config('request.jwt.claims',
  json_build_object('sub', (select id from public.profiles where role = 'admin' limit 1), 'role', 'authenticated')::text, true);
select set_config('test.orig_result',
  (select result from public.championship_matches where id = '<MATCH_ID>'), true);
set local role authenticated;
update public.championship_matches set result = null where id = '<MATCH_ID>';
update public.championship_matches set result = current_setting('test.orig_result') where id = '<MATCH_ID>';
rollback;
