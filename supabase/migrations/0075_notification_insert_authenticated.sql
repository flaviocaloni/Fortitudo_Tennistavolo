-- ============================================================
-- Migration 0075: inserimenti nei log notifiche solo da utenti autenticati (fix B2)
-- Problema: le policy "insert_trigger_only" di notification_delivery (0021) e
-- championship_attendance_notification_events (0026) hanno WITH CHECK (true) senza
-- ruolo: anche anon, con la chiave pubblica, poteva inserire righe false.
-- Soluzione: stessa policy limitata al ruolo authenticated. I log vengono scritti
-- durante le azioni di utenti autenticati (prenotazioni, presenze) o dal service
-- role, che ignora la RLS: nessun cambiamento per i ruoli.
-- La verifica RLS (query pg_class) ha confermato RLS attiva su tutte le tabelle.
-- Eseguire nel SQL Editor di Supabase.
-- ============================================================

drop policy if exists "delivery_insert_trigger_only" on public.notification_delivery;
create policy "delivery_insert_trigger_only"
  on public.notification_delivery
  for insert
  to authenticated
  with check (true);

drop policy if exists "championship_attendance_notification_events_insert_trigger_only"
  on public.championship_attendance_notification_events;
create policy "championship_attendance_notification_events_insert_trigger_only"
  on public.championship_attendance_notification_events
  for insert
  to authenticated
  with check (true);

-- Verifica (atteso: roles = {authenticated} per entrambe)
select tablename, policyname, roles, cmd
from pg_policies
where policyname in ('delivery_insert_trigger_only',
                     'championship_attendance_notification_events_insert_trigger_only');
