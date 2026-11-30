-- ============================================================
-- Migration 0072: protect_profile_fields v2 (fix A2a + M2)
-- Problemi:
--   A2a) via API diretta un admin poteva impostarsi role = 'superadmin'
--        (la regola "solo il superadmin assegna admin/superadmin" esisteva solo nell'app);
--   M2)  via API diretta un amatore/agonista poteva modificare sul proprio profilo
--        certificato medico, tessera FITET, squadra, girone, serie, email, is_active.
-- Regole (identiche a ciò che l'app consente oggi):
--   - service role / SQL editor (auth.uid() nullo): tutto consentito
--     (l'app aggiorna i profili da /admin/utenti con il service role: invariato);
--   - superadmin: tutto consentito;
--   - admin: tutto, tranne assegnare i ruoli admin/superadmin o cambiare il ruolo
--     di chi è già admin/superadmin;
--   - amatore/agonista: solo full_name.
-- Test: supabase/tests/0072_test_protect_profile_fields.sql
-- Eseguire nel SQL Editor di Supabase.
-- ============================================================

create or replace function public.protect_profile_fields()
returns trigger
language plpgsql security definer set search_path = public as $$
declare
  v_role text;
begin
  -- SQL editor / service role / trigger di sistema: sempre consentito
  if auth.uid() is null then
    return new;
  end if;

  v_role := coalesce(public.current_user_role()::text, '');

  if v_role = 'superadmin' then
    return new;
  end if;

  if v_role = 'admin' then
    if new.role is distinct from old.role
       and (new.role::text in ('admin', 'superadmin') or old.role::text in ('admin', 'superadmin')) then
      raise exception 'Solo il superadmin può assegnare o modificare i ruoli admin e superadmin'
        using errcode = '42501';
    end if;
    return new;
  end if;

  -- amatore / agonista: modificabile solo il nome
  if new.role is distinct from old.role
     or new.weekly_limit is distinct from old.weekly_limit
     or new.email is distinct from old.email
     or new.is_active is distinct from old.is_active
     or new.medical_certificate_expiry is distinct from old.medical_certificate_expiry
     or new.fitet_card_number is distinct from old.fitet_card_number
     or new.squadra is distinct from old.squadra
     or new.girone is distinct from old.girone
     or new.serie is distinct from old.serie then
    raise exception 'Puoi modificare solo il tuo nome; gli altri dati sono gestiti dall''admin'
      using errcode = '42501';
  end if;

  return new;
end; $$;
