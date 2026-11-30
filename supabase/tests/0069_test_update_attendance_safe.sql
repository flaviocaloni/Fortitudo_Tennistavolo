-- Test della migrazione 0069 (da eseguire DOPO la 0069, nel SQL Editor).
-- Ogni blocco termina con ROLLBACK: nessun dato viene modificato.
-- Eseguire UN BLOCCO ALLA VOLTA.

-- Blocco 0 — preparazione: annotare una presenza di un agonista su una partita FUTURA
-- e una presenza di un ALTRO agonista (stessa o altra partita futura).
select a.id as attendance_id, a.user_id, p.full_name, a.status, m.scheduled_start_at
from public.championship_match_attendances a
join public.profiles p on p.id = a.user_id
join public.championship_matches m on m.id = a.match_id
where not public.match_has_started(a.match_id)
order by m.scheduled_start_at
limit 10;

-- Blocco 1 — anon: atteso ERRORE "permission denied for function update_attendance_safe"
begin;
set local role anon;
select public.update_attendance_safe('00000000-0000-0000-0000-000000000000', 'ABSENT', null, 'PLAYER');
rollback;

-- Blocco 2 — agonista sulla PROPRIA presenza (partita futura): atteso OK e riga aggiornata,
-- con changed_by_user_id = agonista anche se si passa un altro id.
-- Sostituire <ATT_ID> e <USER_ID> con i valori del blocco 0 (stessa riga).
begin;
select set_config('request.jwt.claims', json_build_object('sub', '<USER_ID>', 'role', 'authenticated')::text, true);
set local role authenticated;
select public.update_attendance_safe('<ATT_ID>', 'ABSENT', '00000000-0000-0000-0000-000000000000', 'PLAYER');
reset role;
select status, changed_by_user_id, change_source from public.championship_match_attendances where id = '<ATT_ID>';
rollback;

-- Blocco 3 — agonista sulla presenza di un ALTRO: atteso ERRORE "Puoi modificare solo la tua presenza"
-- <ATT_ID_ALTRO> = presenza di un altro utente; <USER_ID> = come sopra.
begin;
select set_config('request.jwt.claims', json_build_object('sub', '<USER_ID>', 'role', 'authenticated')::text, true);
set local role authenticated;
select public.update_attendance_safe('<ATT_ID_ALTRO>', 'ABSENT', '<USER_ID>', 'PLAYER');
rollback;

-- Blocco 4 — admin su qualsiasi presenza: atteso OK
begin;
select set_config('request.jwt.claims',
  json_build_object('sub', (select id from public.profiles where role = 'admin' limit 1), 'role', 'authenticated')::text, true);
set local role authenticated;
select public.update_attendance_safe('<ATT_ID_ALTRO>', 'ABSENT', (select auth.uid()), 'ADMIN');
reset role;
select status, change_source from public.championship_match_attendances where id = '<ATT_ID_ALTRO>';
rollback;
