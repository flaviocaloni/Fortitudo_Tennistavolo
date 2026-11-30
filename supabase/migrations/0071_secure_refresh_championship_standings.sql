-- ============================================================
-- Migration 0071: messa in sicurezza di refresh_championship_standings (C1, passo 4 di 4)
-- Problema: la 0035 concede la funzione ad anon e authenticated.
-- Impatto basso (ricalcola soltanto), ma non serve a nessun client: l'app non la chiama,
-- la usano solo i trigger trg_refresh_standings_on_result / _on_completion, che sono
-- SECURITY DEFINER e girano come proprietario.
-- Soluzione: eseguibile solo dal service role. Nessuna modifica al corpo della funzione.
-- Test: supabase/tests/0070_0071_test_service_role_only.sql
-- Eseguire nel SQL Editor di Supabase.
-- ============================================================

revoke all on function public.refresh_championship_standings(uuid) from public, anon, authenticated;
grant execute on function public.refresh_championship_standings(uuid) to service_role;
