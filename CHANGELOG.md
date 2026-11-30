# Changelog

Tutti i cambiamenti significativi del progetto sono documentati in questo file.

## [Non rilasciato]

### 🔐 Sicurezza
- Migrazioni 0068–0071 applicate: le RPC `delete_championship_match`, `update_attendance_safe`, `auto_book_recurring_slots` e `refresh_championship_standings` non sono più eseguibili senza login; controlli di ruolo interni dove servono. Comportamento per ruolo invariato. Test in `supabase/tests/`.
- Dipendenze aggiornate: `next` 16.4.6, `nodemailer` 10.6.2, `@types/nodemailer` 8; `npm audit` senza vulnerabilità.
- Migrazione 0072: `protect_profile_fields` v2 — solo il superadmin gestisce i ruoli admin/superadmin; amatori e agonisti possono modificare solo il proprio nome.
- Migrazione 0073: trigger `bookings_protect_updates` — amatori e agonisti possono solo cancellare proprie prenotazioni future.
- Migrazione 0074: RPC con i nomi dei giocatori solo per utenti autenticati.
- Migrazione 0075: inserimenti nei log notifiche solo da utenti autenticati.
- Supabase Auth: registrazione pubblica disattivata (nuovi utenti solo da `/admin/utenti`).
- Rimosse le API non usate `/api/internal/process-notifications` e `/api/fitet/debug`.
- Cron auto-booking in GET con `CRON_SECRET`, configurato su Vercel il 2026-12-01: il job giornaliero (10:00 UTC) è di nuovo attivo.
- Header HTTP di sicurezza; escape dei valori in email e Telegram; redirect solo verso percorsi interni; link di reset password su `NEXT_PUBLIC_SITE_URL`.

---

## [1.3.0] - 2026-11-30

### ✨ Nuove funzionalità
- **Convocazioni campionato** (0058): convocazioni per partita, pagina statistiche convocazioni con filtri per periodo e squadra, pagina pubblica "convocazioni" con la prossima partita per squadra ordinata per data e serie.
- **Formazioni** (0059–0061, 0067): lettere A/B/C, riserve R1/R2, doppio; copia dalla partita precedente; convocati e formazioni con nomi visibili agli utenti autenticati tramite RPC `SECURITY DEFINER`.
- **Riepilogo convocazioni su Telegram** dall'area admin.
- **Campionato corrente** come impostazione, con scorciatoia admin; convocati nella vista giornata del calendario pubblico.
- **FAQ per ruolo** (`/faq`).
- **Feedback utenti** (0062): pollice su/giù con nota, categorie (bug, risultato inatteso, suggerimento, altro), stati, notifica Telegram configurabile, archivio nascosto di default; disattivo di default.
- **Visibilità calendario** "settimana successiva dal sabato" in alternativa ai N giorni in avanti.
- **Auto-booking**: cron giornaliero (10:00 UTC) con service role; pulsante superadmin "Esegui ora" in `/sys/auto-booking` con riepilogo esito.
- **Gestione ruoli superadmin** (0063): il superadmin può assegnare ruoli admin/superadmin e modificare il limite settimanale.
- **Statistiche: Classifiche allenamento** (beta): % allenamento per utente sugli slot ricorrenti, filtri periodo/tipologia/utenti, default dall'inizio stagione a oggi, semaforo, colonne ordinabili, distribuzione per fascia (<50, 50–79, 80–94, ≥95%), stampa PDF A4 verticale con grafici.
- **Statistiche: Eventi extra** (beta): open day, tornei, pizzate con partecipanti, riempimento e annullamenti.
- **Popup partecipanti slot**: contatori amatori/agonisti, tipologia colorata (amatori blu, agonisti rosso), nomi sempre in nero.
- Footer del sito con link allo shop.

### 🐛 Bug fix
- **Chiusure del centro** di nuovo applicate a tutte le prenotazioni, anche automatiche (0065).
- **Overbooking su slot ricorrenti** ripristinato in `check_booking_valid` (0066).
- **Creazione utenti**: `handle_new_user` valorizza `profiles.email` (0064); messaggi di errore Supabase visibili; aggiornamenti profilo via service role.
- Auto-booking cron non leggeva gli utenti per via della RLS.
- Etichette giorni nella pagina auto-booking (0 = domenica).
- Stato del form feedback admin non aggiornato dopo il salvataggio.
- Mese non valido nella colonna data del calendario campionato.
- Date convocazioni formattate in UTC come il calendario.
- Conteggio partite completate basato sullo stato `COMPLETED`.
- URL relative degli asset FITET nel contenuto proxy.
- Query convocazioni: relazione ambigua e join annidati sostituiti da due passi.

### 🔧 Miglioramenti tecnici
- Runtime Node.js 24.x.
- `getSessionProfile()` memoizzata per richiesta con `cache()` di React (P1 dell'analisi performance).
- Helper condivisi per le statistiche admin (`src/lib/statistiche/helpers.ts`) e pulsante di stampa riutilizzabile.
- Rimosso il link "Calendario Avanzato" dalla navbar superadmin.

### 📚 Documentazione
- README, FEATURES, ADMIN_REPORTS, ROADMAP e CLAUDE.md aggiornati alla v1.3.0.
- Analisi in `docs/`: performance (P1–P6), feedback utenti, eliminazione utenti (problema aperto).
- Skill di progetto `test-pagine-ruoli` con la checklist per i quattro ruoli.

### 🗄️ Migrazioni da applicare
0058 → 0067, in ordine, nel SQL Editor di Supabase.

---

## [1.2.0] - 2026-10-08

### ✨ Nuove Funzionalità
- **Timezone Fix:** Corretto il doppio utilizzo di timezone conversion nel calendario campionato
- **UTC Display:** Il calendario mostra direttamente gli orari in UTC senza conversioni locali
- **Pizza Slot UI:** Aggiunto contatore di partecipanti negli slot pizza (modal)
- **Pizza Filtering:** Migliorato il filtraggio delle prenotazioni pizza per slot

### 🐛 Bug Fixes
- Risolto problema di flash behavior (17:15 → 19:15) causato da hydration mismatch tra server e client
- Corretto utilizzo di `getHours()` (local time) → `getUTCHours()` (UTC puro) nel `calendario-filters.tsx`
- Fissato filtraggio delle prenotazioni pizza da client-side a server-side con query parameter `slot_id`
- Aggiunto `SET search_path = public` e schema prefixes espliciti nella RPC `get_slot_participants`

### 📚 Documentazione
- Creato CHANGELOG.md completo con tutte le versioni
- Aggiornato README.md con architettura, features e guida allo sviluppo
- Documentate tutte le migrazioni SQL (0001-0057)
- Documentati i moduli principali: autenticazione, prenotazioni, campionato, pizza

### 🔧 Miglioramenti Tecnici
- Migrazione 0057: Aggiunto campo `selected_participants` a RPC `get_slot_participants`
- Refactored `calendario-filters.tsx` per usare metodi UTC puri
- API pizza bookings: Cambio da filtraggio per nome a filtraggio per `slot_id`
- Removed debug logging di timezone dalla production

### 🚀 Deploy
- Vercel: Deployato correttamente con support UTC diretto
- GitHub Actions: Supabase Preview ha un problema di schema persistence (non critico)

---

## [1.1.0] - 2026-10-05

### ✨ Nuove Funzionalità
- **Championship Match Updates:** Implementata importazione e aggiornamento di 20 match da CSV
- **RLS Improvements:** Migration 0033 per fix accesso nomi agonisti tramite SECURITY DEFINER RPC
- **Attendance Notifications:** Implementate notifiche email e Telegram per presenze campionato

### 🐛 Bug Fixes
- Risolto problema di RLS su profile names in `match_attendances`
- Fissato `current_user_role()` function con GRANT EXECUTE su authenticated role
- Corretto accesso alle presenze della squadra per giocatori non-admin

### 📊 Features
- Migration 0032: Aggiunto `get_match_attendances_with_profiles` RPC con SECURITY DEFINER
- Migration 0033: Permette ai giocatori di vedere nomi squadra nonostante RLS
- Championship attendance history logging implementato

---

## [1.0.0] - 2026-09-30

### 🚀 Release Iniziale
- **Architettura:** Next.js 16 + Supabase (PostgreSQL + Auth + RLS)
- **Features Principali:**
  - Sistema di prenotazioni slot allenamenti con limite settimanale
  - Calendario pubblico e admin per visualizzazione slot
  - Gestione presenze campionato con notifiche
  - Sistema di ruoli (admin, agonista, amatore) con RLS

### 📦 Moduli Core
- **Authentication:** Supabase Auth con social login (Google)
- **Bookings:** Prenotazioni slot ricorrenti con selected_participants
- **Pizza Slots:** Slot pizza senza limiti settimanali
- **Championship:** Gestione partite, presenze, notifiche
- **Notifications:** Email (Gmail OAuth), Telegram per campionato

### 🗄️ Database
- 57 migrazioni SQL (0001-0057)
- Row-Level Security (RLS) policies su tutte le tabelle sensibili
- RPC functions con SECURITY DEFINER per operazioni privilegiate
- Triggers per logging e validazioni

### 📱 UI/UX
- Responsive design con Tailwind CSS
- Dark mode support
- Modali e componenti riutilizzabili
- Calendario interattivo per visualizzazione slot

### 🔐 Sicurezza
- Autenticazione tramite Supabase Auth
- Row-Level Security su tutte le query
- Server Actions per form submissions
- Credenziali segrete in `.env.local` (gitignored)

### 📝 Documentazione
- CLAUDE.md con setup e credenziali
- Migrazioni SQL numerate e ordinate
- Commenti nel codice per logica complessa
- Type safety con TypeScript

---

## Convenzioni di Versionamento

Questo progetto segue [Semantic Versioning](https://semver.org/):

- **MAJOR:** Breaking changes (es: rimozione di features, cambio API)
- **MINOR:** Nuove features o improvements (es: new features, nuove colonne nel DB)
- **PATCH:** Bug fixes (es: correzioni di logica, piccoli aggiustamenti)

**Formato:** `[MAJOR].[MINOR].[PATCH]`

---

## Release Timeline

| Versione | Data | Focus |
|----------|------|-------|
| 1.0.0 | 2026-09-30 | MVP iniziale |
| 1.1.0 | 2026-10-05 | Championship improvements + RLS fixes |
| 1.2.0 | 2026-10-08 | Timezone fixes + UI improvements |
| 1.3.0 | 2026-11-30 | Convocazioni e formazioni, feedback, FAQ, auto-booking, statistiche allenamento |

---

## Deploy History

- **Staging:** GitHub Deployments (Supabase Preview)
- **Production:** Vercel (https://fortitudo-tennistavolo.vercel.app)
- **Database:** Supabase PostgreSQL (kzlnxnfwwfgqmqcvdyox)
