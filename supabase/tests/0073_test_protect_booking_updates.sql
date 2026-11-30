-- Test della migrazione 0073 (dopo la 0073, nel SQL Editor). Ogni blocco chiude con ROLLBACK.
-- Eseguire UN BLOCCO ALLA VOLTA. I blocchi 1-3 usano una prenotazione FUTURA attiva di un
-- amatore/agonista; il blocco 4 una sua prenotazione CANCELLATA.

-- Blocco 0 — individua i dati di prova
select b.id, b.user_id, p.role, b.session_date, b.status, b.is_overbooking
from public.bookings b join public.profiles p on p.id = b.user_id
where p.role in ('amatore', 'agonista')
  and ((b.status = 'active' and b.session_date >= current_date) or b.status = 'cancelled')
order by b.status, b.session_date
limit 10;

-- Blocco 1 — l'utente cancella la propria prenotazione futura (come fa l'app): atteso OK (1 riga)
-- Sostituire <BOOKING_ID> e <USER_ID> (prenotazione attiva futura).
begin;
select set_config('request.jwt.claims', json_build_object('sub', '<USER_ID>', 'role', 'authenticated')::text, true);
set local role authenticated;
update public.bookings set status = 'cancelled', cancelled_at = now(), cancelled_by = '<USER_ID>'
where id = '<BOOKING_ID>' and status = 'active';
rollback;

-- Blocco 2 — l'utente sposta la prenotazione su un'altra data: atteso ERRORE "Puoi solo cancellare..."
begin;
select set_config('request.jwt.claims', json_build_object('sub', '<USER_ID>', 'role', 'authenticated')::text, true);
set local role authenticated;
update public.bookings set session_date = session_date + 7 where id = '<BOOKING_ID>';
rollback;

-- Blocco 3 — l'utente si toglie dalla lista d'attesa: atteso ERRORE "Puoi solo cancellare..."
begin;
select set_config('request.jwt.claims', json_build_object('sub', '<USER_ID>', 'role', 'authenticated')::text, true);
set local role authenticated;
update public.bookings set is_overbooking = false where id = '<BOOKING_ID>';
rollback;

-- Blocco 4 — l'utente riattiva una propria prenotazione cancellata: atteso ERRORE "Puoi solo cancellare..."
-- Sostituire <CANCELLED_ID> e <USER_ID2> (proprietario).
begin;
select set_config('request.jwt.claims', json_build_object('sub', '<USER_ID2>', 'role', 'authenticated')::text, true);
set local role authenticated;
update public.bookings set status = 'active' where id = '<CANCELLED_ID>';
rollback;

-- Blocco 5 — admin cancella la prenotazione di un altro (come /admin/prenotazioni): atteso OK
begin;
select set_config('request.jwt.claims',
  json_build_object('sub', (select id from public.profiles where role = 'admin' limit 1), 'role', 'authenticated')::text, true);
set local role authenticated;
update public.bookings set status = 'cancelled', cancelled_at = now(), cancelled_by = (select auth.uid())
where id = '<BOOKING_ID>' and status = 'active';
rollback;
