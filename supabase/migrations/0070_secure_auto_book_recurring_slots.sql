-- ============================================================
-- Migration 0070: messa in sicurezza di auto_book_recurring_slots (C1, passo 3 di 4)
-- Problema: 0037/0038 concedono la funzione ad anon e authenticated: chiunque poteva
-- creare prenotazioni automatiche per gli utenti abilitati su date arbitrarie.
-- Soluzione: eseguibile solo dal service role. Il job auto-booking (cron e pulsante
-- "Esegui ora" in /sys) usa già il client service role: comportamento invariato.
-- Nessuna modifica al corpo della funzione.
-- Test: supabase/tests/0070_0071_test_service_role_only.sql
-- Eseguire nel SQL Editor di Supabase.
-- ============================================================

revoke all on function public.auto_book_recurring_slots(uuid, date, date) from public, anon, authenticated;
grant execute on function public.auto_book_recurring_slots(uuid, date, date) to service_role;
