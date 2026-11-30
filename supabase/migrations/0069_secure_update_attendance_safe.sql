-- ============================================================
-- Migration 0069: messa in sicurezza di update_attendance_safe (C1, passo 2 di 4)
-- Problema: la 0030 concede la funzione ad anon, aggiorna qualsiasi presenza
-- e lascia decidere al chiamante chi risulta autore della modifica.
-- Soluzione:
--   - eseguibile solo da utenti autenticati (revoca da anon e public);
--   - admin, superadmin e service role: invariati (qualsiasi presenza);
--   - altri utenti (agonisti): solo la propria presenza e solo prima dell'inizio
--     della partita (stessa regola già applicata dall'app), autore forzato a sé stessi;
--   - search_path fissato.
-- Comportamento per ogni ruolo invariato rispetto a quanto consente l'app.
-- Test: supabase/tests/0069_test_update_attendance_safe.sql
-- Eseguire nel SQL Editor di Supabase.
-- ============================================================

create or replace function public.update_attendance_safe(
  attendance_id_param uuid,
  status_param text,
  changed_by_param uuid,
  source_param text
)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid;
  v_match_id uuid;
begin
  if coalesce(auth.role(), '') <> 'service_role'
     and coalesce(public.current_user_role()::text, '') not in ('admin', 'superadmin') then

    select user_id, match_id into v_user_id, v_match_id
    from public.championship_match_attendances
    where id = attendance_id_param;

    if v_user_id is null then
      return; -- come prima: id inesistente = nessuna modifica
    end if;

    if auth.uid() is null or v_user_id <> auth.uid() then
      raise exception 'Puoi modificare solo la tua presenza'
        using errcode = '42501';
    end if;

    if public.match_has_started(v_match_id) then
      raise exception 'Non puoi modificare la presenza dopo l''inizio della partita'
        using errcode = '42501';
    end if;

    changed_by_param := auth.uid();
  end if;

  -- Stessa logica della 0030
  alter table public.championship_match_attendances disable trigger user;

  update public.championship_match_attendances
  set status = status_param::public.attendance_status,
      changed_by_user_id = changed_by_param,
      change_source = source_param::public.attendance_change_source,
      changed_at = now()
  where id = attendance_id_param;

  alter table public.championship_match_attendances enable trigger user;
end;
$$;

revoke all on function public.update_attendance_safe(uuid, text, uuid, text) from public, anon;
grant execute on function public.update_attendance_safe(uuid, text, uuid, text) to authenticated, service_role;
