-- ============================================================
-- Migration 0073: controllo sulle modifiche alle prenotazioni (fix M1)
-- Problema: la policy "bookings update" consente all'utente di modificare ogni colonna
-- delle proprie prenotazioni e check_booking_valid scatta solo in INSERT. Via API
-- diretta si poteva riattivare una prenotazione cancellata (scavalcando capienza,
-- limite e chiusure), spostarla su un altro slot o data, togliersi dalla lista
-- d'attesa, cancellare prenotazioni passate.
-- Regole (identiche a ciò che l'app consente oggi):
--   - service role / SQL editor (auth.uid() nullo): tutto consentito;
--   - admin e superadmin: tutto consentito;
--   - aggiornamenti fatti da altri trigger (es. promozione dalla lista d'attesa,
--     0018): consentiti;
--   - amatore/agonista: solo cancellazione (active -> cancelled) di una prenotazione
--     non passata, con cancelled_by = sé stessi; nessun'altra colonna modificabile.
-- Test: supabase/tests/0073_test_protect_booking_updates.sql
-- Eseguire nel SQL Editor di Supabase.
-- ============================================================

create or replace function public.protect_booking_updates()
returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if auth.uid() is null or pg_trigger_depth() > 1 then
    return new;
  end if;

  if coalesce(public.current_user_role()::text, '') in ('admin', 'superadmin') then
    return new;
  end if;

  if not (old.status = 'active' and new.status = 'cancelled') then
    raise exception 'Puoi solo cancellare una prenotazione attiva'
      using errcode = '42501';
  end if;

  -- data non passata (tollerante sul fuso: basta che non sia passata in UTC o a Roma)
  if old.session_date < least(current_date, (now() at time zone 'Europe/Rome')::date) then
    raise exception 'Non puoi modificare una prenotazione passata'
      using errcode = '42501';
  end if;

  if new.cancelled_by is distinct from auth.uid() then
    raise exception 'Dati di cancellazione non validi'
      using errcode = '42501';
  end if;

  -- tutte le altre colonne restano invariate
  if (to_jsonb(new) - array['status', 'cancelled_at', 'cancelled_by'])
     is distinct from (to_jsonb(old) - array['status', 'cancelled_at', 'cancelled_by']) then
    raise exception 'Puoi solo cancellare una prenotazione attiva'
      using errcode = '42501';
  end if;

  return new;
end; $$;

drop trigger if exists bookings_protect_updates on public.bookings;
create trigger bookings_protect_updates
  before update on public.bookings
  for each row execute function public.protect_booking_updates();
