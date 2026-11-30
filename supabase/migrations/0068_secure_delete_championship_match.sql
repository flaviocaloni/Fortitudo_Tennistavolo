-- ============================================================
-- Migration 0068: messa in sicurezza di delete_championship_match (C1, passo 1 di 4)
-- Problema: la 0028 concede la funzione ad anon e non controlla il ruolo.
-- Chiunque con la chiave pubblica poteva cancellare una partita.
-- Soluzione:
--   - eseguibile solo da utenti autenticati (revoca da anon e public);
--   - controllo interno: solo admin o superadmin (o service role);
--   - search_path fissato.
-- Comportamento per admin e superadmin invariato (stessa cancellazione della 0028).
-- Test: supabase/tests/0068_test_delete_championship_match.sql
-- Eseguire nel SQL Editor di Supabase.
-- ============================================================

create or replace function public.delete_championship_match(match_id_param uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if coalesce(auth.role(), '') <> 'service_role'
     and coalesce(public.current_user_role()::text, '') not in ('admin', 'superadmin') then
    raise exception 'Operazione riservata agli amministratori'
      using errcode = '42501';
  end if;

  -- Stessa logica della 0028
  alter table public.championship_match_audit disable trigger user;
  alter table public.championship_matches disable trigger user;
  alter table public.championship_match_attendances disable trigger user;

  delete from public.championship_match_audit where match_id = match_id_param;
  delete from public.championship_match_attendances where match_id = match_id_param;
  delete from public.championship_matches where id = match_id_param;

  alter table public.championship_match_audit enable trigger user;
  alter table public.championship_matches enable trigger user;
  alter table public.championship_match_attendances enable trigger user;
end;
$$;

revoke all on function public.delete_championship_match(uuid) from public, anon;
grant execute on function public.delete_championship_match(uuid) to authenticated, service_role;
