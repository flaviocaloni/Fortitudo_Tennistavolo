-- Test della migrazione 0072 (dopo la 0072, nel SQL Editor). Ogni blocco chiude con ROLLBACK.
-- Eseguire UN BLOCCO ALLA VOLTA.

-- Blocco 1 — amatore cambia il proprio nome: atteso OK (1 riga)
begin;
select set_config('test.uid', (select id::text from public.profiles where role = 'amatore' limit 1), true);
select set_config('request.jwt.claims', json_build_object('sub', current_setting('test.uid'), 'role', 'authenticated')::text, true);
set local role authenticated;
update public.profiles set full_name = full_name || ' (test)' where id = current_setting('test.uid')::uuid;
rollback;

-- Blocco 2 — amatore cambia la propria scadenza certificato: atteso ERRORE "Puoi modificare solo il tuo nome"
begin;
select set_config('test.uid', (select id::text from public.profiles where role = 'amatore' limit 1), true);
select set_config('request.jwt.claims', json_build_object('sub', current_setting('test.uid'), 'role', 'authenticated')::text, true);
set local role authenticated;
update public.profiles set medical_certificate_expiry = date '2099-12-31' where id = current_setting('test.uid')::uuid;
rollback;

-- Blocco 3 — admin si promuove superadmin: atteso ERRORE "Solo il superadmin può assegnare..."
begin;
select set_config('test.uid', (select id::text from public.profiles where role = 'admin' limit 1), true);
select set_config('request.jwt.claims', json_build_object('sub', current_setting('test.uid'), 'role', 'authenticated')::text, true);
set local role authenticated;
update public.profiles set role = 'superadmin' where id = current_setting('test.uid')::uuid;
rollback;

-- Blocco 4 — admin cambia limite e certificato di un amatore: atteso OK (1 riga)
begin;
select set_config('request.jwt.claims',
  json_build_object('sub', (select id from public.profiles where role = 'admin' limit 1), 'role', 'authenticated')::text, true);
select set_config('test.target', (select id::text from public.profiles where role = 'amatore' limit 1), true);
set local role authenticated;
update public.profiles set weekly_limit = 2, medical_certificate_expiry = date '2099-12-31'
where id = current_setting('test.target')::uuid;
rollback;

-- Blocco 5 — superadmin promuove un amatore ad admin: atteso OK (1 riga)
begin;
select set_config('request.jwt.claims',
  json_build_object('sub', (select id from public.profiles where role = 'superadmin' limit 1), 'role', 'authenticated')::text, true);
select set_config('test.target', (select id::text from public.profiles where role = 'amatore' limit 1), true);
set local role authenticated;
update public.profiles set role = 'admin' where id = current_setting('test.target')::uuid;
rollback;
