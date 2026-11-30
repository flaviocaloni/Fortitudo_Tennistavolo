# Analisi di sicurezza — interventi applicati

**Analisi:** 2026-11-30 · **Interventi:** 2026-12-01 · **Versione:** v1.3.0 + fix di sicurezza (vedi CHANGELOG, sezione "Non rilasciato").

Questo documento registra le correzioni di sicurezza applicate. I punti ancora aperti sono tracciati in un documento riservato, non pubblicato nel repository.

## Vincolo rispettato

Nessun intervento ha cambiato funzionalità o visibilità per tipologia di profilo (amatore, agonista, admin, superadmin). Ogni correzione replica a livello di database o di server le regole che l'app applicava già nell'interfaccia.

## Metodo

- Analisi statica di codice, migrazioni, configurazione e storia git; `npm audit`.
- Correzioni rilasciate **una alla volta**: una migrazione per funzione, applicata nel SQL Editor di Supabase, ciascuna con il proprio script di test in `supabase/tests/` (eseguito in transazione con `rollback`).
- Verifica dall'esterno dopo ogni passo, con chiamate di sola lettura o con id inesistenti (nessun dato modificato).

---

## Interventi applicati

| ID | Gravità | Problema | Correzione | Dove | Verifica |
|---|---|---|---|---|---|
| C1 | Critica | Quattro funzioni RPC `SECURITY DEFINER` eseguibili senza login (cancellazione partite, modifica presenze, auto-booking, ricalcolo classifica) | Revoca ad `anon`; controlli di ruolo interni; `search_path` fissato; auto-booking e ricalcolo classifica solo service role | Migrazioni 0068, 0069, 0070, 0071 | Chiamate senza login → 401; service role → OK |
| C3 | Critica | Dipendenze con vulnerabilità note (Next.js 16.3.0, nodemailer 6, altre) | `next` 16.4.6, `nodemailer` 10.6.2, `@types/nodemailer` 8, `npm audit fix` | `package.json` | `npm audit`: 0 vulnerabilità; build e smoke test OK |
| A1 | Alta | API interna di invio notifiche senza autorizzazione, non usata dall'app | Route rimossa | `src/app/api/internal/` | Route non più raggiungibile |
| A2a | Alta | Via API diretta un admin poteva assegnarsi il ruolo superadmin | Trigger `protect_profile_fields` v2: solo il superadmin assegna o modifica i ruoli admin/superadmin | Migrazione 0072 | Test SQL; gestione utenti via service role invariata |
| A3 | Alta | Registrazione pubblica attiva su Supabase Auth | "Allow new users to sign up" disattivato; nuovi utenti solo da `/admin/utenti` | Dashboard Supabase | Impostazione confermata |
| M1 | Media | Modifica diretta delle prenotazioni senza le validazioni dell'inserimento | Trigger `bookings_protect_updates`: amatori/agonisti possono solo cancellare proprie prenotazioni future | Migrazione 0073 | Test SQL; promozione dalla lista d'attesa invariata |
| M2 | Media | L'utente poteva modificare da sé certificato medico, tessera FITET, squadra, email, stato | Stesso trigger della 0072: amatori/agonisti modificano solo il nome | Migrazione 0072 | Test SQL |
| M3 | Media | Cron auto-booking con intestazione falsificabile e, di fatto, non eseguito (metodo errato e redirect al login) | Handler `GET` con `Authorization: Bearer CRON_SECRET`; `/api/cron/` escluso dal redirect; segreto configurato su Vercel | `src/app/api/cron/auto-booking/route.ts`, middleware | Senza segreto → 401; esecuzione con segreto → OK |
| M4 | Media | Nessun header di sicurezza HTTP | `X-Frame-Options`, `X-Content-Type-Options`, `Referrer-Policy`, `Permissions-Policy`, HSTS | `next.config.mjs` | Header presenti in produzione |
| M5 | Media | Valori di testo libero inseriti senza escape in email e messaggi Telegram | Escape HTML di nomi, titoli e date | `src/lib/services/` | Build OK |
| M6 | Media | RPC con i nomi dei giocatori eseguibili senza login | Revoca ad `anon`; `search_path` fissato | Migrazione 0074 | Senza login → 401; autenticati → OK |
| B1 (parziale) | Bassa | Endpoint di debug FITET pubblico | Route rimossa | `src/app/api/fitet/debug` | Route non più raggiungibile |
| B2 | Bassa | Inserimenti nei log notifiche consentiti anche senza login | Policy di inserimento limitate a `authenticated`; RLS confermata attiva su tutte le 31 tabelle | Migrazione 0075 | Query `pg_policies` |
| B3 | Bassa | Parametro di redirect non validato dopo prenotazione/cancellazione | Solo percorsi interni | `src/lib/actions/bookings.ts` | Type-check OK |
| B7 | Bassa | Link di reset password costruito sull'URL della singola deployment | Uso di `NEXT_PUBLIC_SITE_URL` | `src/lib/actions/auth.ts` | Type-check OK |

## Verificato corretto (nessun intervento necessario)

- Nessun segreto reale nei file tracciati né nella storia git; la service role key non è mai esposta al client.
- Le server action privilegiate ricontrollano il ruolo lato server prima di usare il service role.
- Il parametro `next` di `auth/callback` è limitato a percorsi interni.
- `handle_new_user` non consente di registrarsi come admin o superadmin.
- Le RPC dei partecipanti e delle convocazioni espongono solo nome, ruolo e convocazione, coerentemente con la visibilità voluta.
- Nessun `dangerouslySetInnerHTML` nel codice.

## Come rieseguire le verifiche

- Script di test: `supabase/tests/00xx_*.sql` (ogni blocco in transazione con `rollback`).
- Checklist funzionale per ruolo: `.claude/skills/test-pagine-ruoli/SKILL.md`.

> Documento redatto con il supporto di strumenti di IA e verificato sugli esiti dei test.
