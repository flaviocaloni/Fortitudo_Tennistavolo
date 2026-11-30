-- Test della migrazione 0068 (da eseguire DOPO la 0068, nel SQL Editor).
-- Tutto avviene in una transazione chiusa con ROLLBACK: nessun dato viene modificato.
-- Si usa un id partita inesistente, quindi anche il caso "admin" non cancella nulla.
-- Eseguire UN BLOCCO ALLA VOLTA e confrontare con il risultato atteso.

-- Blocco 1 — anon: atteso ERRORE "permission denied for function delete_championship_match"
begin;
set local role anon;
select public.delete_championship_match('00000000-0000-0000-0000-000000000000');
rollback;

-- Blocco 2 — utente autenticato non admin (amatore): atteso ERRORE "Operazione riservata agli amministratori"
begin;
select set_config('request.jwt.claims',
  json_build_object('sub', (select id from public.profiles where role = 'amatore' limit 1), 'role', 'authenticated')::text, true);
set local role authenticated;
select public.delete_championship_match('00000000-0000-0000-0000-000000000000');
rollback;

-- Blocco 3 — admin: atteso OK (nessuna riga cancellata, l'id non esiste)
begin;
select set_config('request.jwt.claims',
  json_build_object('sub', (select id from public.profiles where role = 'admin' limit 1), 'role', 'authenticated')::text, true);
set local role authenticated;
select public.delete_championship_match('00000000-0000-0000-0000-000000000000');
rollback;

-- Blocco 4 — superadmin: atteso OK
begin;
select set_config('request.jwt.claims',
  json_build_object('sub', (select id from public.profiles where role = 'superadmin' limit 1), 'role', 'authenticated')::text, true);
set local role authenticated;
select public.delete_championship_match('00000000-0000-0000-0000-000000000000');
rollback;
