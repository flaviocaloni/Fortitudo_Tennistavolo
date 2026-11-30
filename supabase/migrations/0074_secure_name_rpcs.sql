-- ============================================================
-- Migration 0074: RPC con i nomi dei giocatori solo per utenti autenticati (fix M6)
-- Problema: get_team_players_with_profiles (0031) e get_match_attendances_with_profiles
-- (0033) sono concesse ad anon e non fissano search_path. La prima restituisce
-- nome e ruolo dei giocatori di una squadra anche senza login.
-- Soluzione: revoca da anon/public, search_path fissato. Le pagine che le usano
-- (dettaglio squadra, presenze partita) richiedono già il login: per i ruoli
-- autenticati nulla cambia. Nessuna modifica al corpo delle funzioni.
-- Test: supabase/tests/0074_test_secure_name_rpcs.sql
-- Eseguire nel SQL Editor di Supabase.
-- ============================================================

alter function public.get_team_players_with_profiles(uuid) set search_path = public;
alter function public.get_match_attendances_with_profiles(uuid) set search_path = public;

revoke all on function public.get_team_players_with_profiles(uuid) from public, anon;
revoke all on function public.get_match_attendances_with_profiles(uuid) from public, anon;

grant execute on function public.get_team_players_with_profiles(uuid) to authenticated, service_role;
grant execute on function public.get_match_attendances_with_profiles(uuid) to authenticated, service_role;
