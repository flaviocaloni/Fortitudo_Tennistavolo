# 🏓 Fortitudo Tennistavolo — Booking & Management App

**App web per la gestione di prenotazioni allenamenti, eventi, campionati, convocazioni e partecipanti della società di tennistavolo Fortitudo.**

- 🌐 **Live:** https://fortitudo-tennistavolo.vercel.app
- 📦 **Versione:** v1.3.0 (2026-11-30)
- 🔧 **Stack:** Next.js 16 + Supabase + Vercel

---

## 📋 Indice

1. [Features](#-features)
2. [Ruoli e accessi](#-ruoli-e-accessi)
3. [Architettura](#-architettura)
4. [Setup e installazione](#-setup-e-installazione)
5. [Struttura progetto](#-struttura-progetto)
6. [Database e migrazioni](#-database-e-migrazioni)
7. [Moduli principali](#-moduli-principali)
8. [Deploy](#-deploy)
9. [Troubleshooting](#-troubleshooting)
10. [Documentazione correlata](#-documentazione-correlata)

---

## ✨ Features

### 📅 Prenotazioni allenamenti
- **Slot ricorrenti** settimanali per stagione (giorno, orario, capienza, pubblico: misto / agonisti / amatori).
- **Limite settimanale** per utente (`profiles.weekly_limit`), applicato solo agli allenamenti ricorrenti: eventi e pizzate non contano.
- **Overbooking** sugli slot ricorrenti pieni (lista d'attesa); bloccato sugli eventi.
- **Chiusure del centro**: nessuna prenotazione, anche automatica, nei giorni di chiusura.
- **Visibilità calendario** configurabile: N giorni in avanti oppure "settimana successiva dal sabato".
- **Auto-booking**: l'utente abilitato sceglie gli slot ricorrenti da prenotare in automatico; job giornaliero su 30 giorni, avviabile anche a mano dal superadmin.
- **Popup partecipanti** per ogni slot: contatori amatori/agonisti, tipologia colorata (amatori blu, agonisti rosso), confermati e lista d'attesa.

### 🎉 Eventi extra e pizzate
- Slot **EVENT** (open day, tornei, altri eventi) e **PIZZA** con numero di partecipanti per prenotazione.
- Clonazione rapida di eventi e pizzate.

### 🏆 Campionato
- Campionati, squadre, partite, classifica, calendario, import/export CSV.
- **Presenze** (PRESENT/ABSENT) con storico e notifiche email + Telegram.
- **Convocazioni** per partita e pagina pubblica delle ultime convocazioni (prossima partita per squadra).
- **Formazioni** per partita: lettere A, B, C, riserve R1 e R2, doppio; copia dalla partita precedente.
- Riepilogo convocazioni su **Telegram** dall'area admin.
- Integrazione dati **FITET** (ricerca atleti, profilo, proxy pagine FITET).

### 📊 Statistiche
- Statistiche personali (`/statistiche`).
- Statistiche amministrative (`/admin/statistiche`): riepilogo prenotazioni, certificati medici, grafico prenotazioni, pizza, convocazioni, **Classifiche allenamento** (beta) ed **Eventi extra** (beta). Vedi [ADMIN_REPORTS.md](ADMIN_REPORTS.md).

### 💬 Supporto utenti
- **FAQ** per ruolo (`/faq`).
- **Feedback** utenti (pollice su/giù + nota, categorie, notifica Telegram), attivabile dall'admin e disattivo di default.

### 👤 Profilo
- Dati anagrafici, certificato medico con scadenza, tessera FITET, preferenze notifiche, cambio password.

---

## 👥 Ruoli e accessi

| Ruolo | Accesso |
|---|---|
| `amatore` | Calendario, prenotazioni personali, profilo, FAQ, feedback, risultati |
| `agonista` | Come amatore + pagine campionato (calendario, squadre, classifica, le mie partite, convocazioni) |
| `admin` | Come agonista + area `/admin/*` |
| `superadmin` | Tutto, incluse `/sys/*` (auto-booking manuale, abilitazione login Google) e assegnazione ruoli admin/superadmin |

Le guardie sono in `src/app/admin/layout.tsx` (`isAdmin`) e `src/app/sys/layout.tsx` (`isSuperAdmin`). La checklist di test per ruolo è nella skill `.claude/skills/test-pagine-ruoli/SKILL.md`.

---

## 🏗️ Architettura

### Stack tecnologico
- **Runtime:** Node.js 24.x (`.nvmrc`)
- **Frontend:** Next.js 16 App Router (React 19) + TypeScript + Tailwind CSS
- **Backend:** Server Components, Server Actions, API Routes
- **Database:** Supabase (PostgreSQL) con RLS
- **Auth:** Supabase Auth (email/password, Google opzionale)
- **Deploy:** Vercel (deploy automatico su push a `main`, cron giornaliero)
- **Notifiche:** Gmail API (OAuth) + Telegram Bot API
- **Analytics:** Vercel Analytics

### Flusso dati
1. Pagine server → client Supabase con sessione utente (RLS applicata).
2. Operazioni admin → client con service role (`createAdminClient`).
3. RPC `SECURITY DEFINER` → letture controllate che la RLS nasconderebbe (es. partecipanti slot, convocati con nomi).
4. Trigger DB → validazione prenotazioni (`check_booking_valid`), protezione campi profilo, logging.

`getSessionProfile()` è memoizzata per richiesta con `cache()` di React (vedi [docs/analisi-performance.md](docs/analisi-performance.md)).

---

## 🚀 Setup e installazione

### Prerequisiti
- Node.js 24.x
- npm
- Git

### Quick start

```bash
git clone https://github.com/flaviocaloni/Fortitudo_Tennistavolo.git
cd Fortitudo_Tennistavolo
cp .env.example .env.local   # compilare con i valori reali
npm install
npm run dev
```

App su `http://localhost:3000`.

### Variabili d'ambiente

| Variabile | Uso |
|---|---|
| `NEXT_PUBLIC_SUPABASE_URL` | URL progetto Supabase |
| `NEXT_PUBLIC_SUPABASE_ANON_KEY` | Chiave pubblica (query con RLS) |
| `SUPABASE_SERVICE_ROLE_KEY` | Solo server: operazioni admin e cron |
| `NEXT_PUBLIC_SITE_URL` | URL pubblico dell'app |
| `GMAIL_USER`, `GMAIL_CLIENT_ID`, `GMAIL_CLIENT_SECRET`, `GMAIL_REFRESH_TOKEN` | Invio email |
| `TELEGRAM_BOT_TOKEN`, `TELEGRAM_CHANNEL_ID` | Notifiche Telegram |

`.env.local` è nel `.gitignore`: non committarlo mai.

---

## 📁 Struttura progetto

```
tennistavolo-booking/
├── src/
│   ├── app/
│   │   ├── calendario/              # Calendario privato + auto-booking
│   │   ├── calendario-pubblico/     # Calendario pubblico + giornate campionato
│   │   ├── campionato/              # Campionato e convocazioni
│   │   ├── prenotazioni/ profilo/ statistiche/ faq/ feedback/ risultati/
│   │   ├── admin/                   # Area admin (slot, utenti, stagioni, campionato, statistiche, feedback, notifiche)
│   │   ├── sys/                     # Area superadmin
│   │   └── api/                     # Cron, FITET, notifiche, Telegram, pizza
│   ├── components/                  # Componenti React
│   └── lib/
│       ├── actions/                 # Server Actions
│       ├── supabase/                # Client e query Supabase
│       ├── services/                # Job auto-booking, email, Telegram
│       ├── statistiche/             # Helper statistiche admin
│       └── utils/                   # Ruoli e utilità
├── supabase/migrations/             # Migrazioni SQL 0001–0067
├── docs/                            # Analisi tecniche
├── .claude/skills/                  # Skill di progetto (test per ruolo)
└── vercel.json                      # Cron auto-booking
```

---

## 🗄️ Database e migrazioni

### Tabelle principali
- `profiles` — utenti, ruolo, limite settimanale
- `seasons`, `training_slots`, `club_closures`, `app_settings`
- `bookings` — prenotazioni (attive/annullate, overbooking, partecipanti)
- `booking_history` — storico modifiche prenotazioni
- `championships`, `championship_teams`, `championship_team_players`, `championship_matches`, `championship_standings`
- `championship_match_attendances`, `championship_attendance_history`, `championship_match_convocations`, `championship_match_lineups`
- `feedback`, `feedback_replies`
- `user_auto_booking_enabled`, `user_slot_auto_booking`
- `notification_configs`, `notification_delivery`, `notification_audit`, `championship_attendance_notification_events`
- tabelle `*_audit` del campionato

### Migrazioni
Le migrazioni sono in `supabase/migrations/` (0001 → 0067) e vanno eseguite **in ordine** nel SQL Editor di Supabase.

| Intervallo | Contenuto |
|---|---|
| 0001–0015 | Schema base, ruoli, RLS |
| 0016–0025 | Prenotazioni, overbooking |
| 0026–0035 | Campionato, presenze, RPC con nomi |
| 0036–0057 | Auto-booking, pizza, notifiche |
| 0058–0061 | Convocazioni e formazioni |
| 0062 | Feedback |
| 0063–0064 | Gestione ruoli superadmin, email su nuovo utente |
| 0065–0066 | Ripristino chiusure e overbooking in `check_booking_valid` |
| 0067 | Riserve R1/R2 nelle formazioni |

---

## 📦 Moduli principali

| Modulo | File |
|---|---|
| Sessione e profilo | `src/lib/supabase/server.ts` |
| Prenotazioni | `src/lib/actions/bookings.ts`, `src/lib/dates.ts` |
| Auto-booking | `src/lib/actions/auto-booking.ts`, `src/lib/services/auto-booking-job.ts`, `src/app/api/cron/auto-booking/route.ts` |
| Campionato | `src/lib/actions/championships.ts`, `src/lib/supabase/championships.ts` |
| Notifiche | `src/lib/services/email-sender.ts`, `telegram-sender.ts`, `recipients-resolver.ts` |
| Impostazioni | `src/lib/settings.ts` (stagione corrente, visibilità calendario) |
| Feedback / FAQ | `src/lib/feedback.ts`, `src/lib/faq.ts` |
| Statistiche admin | `src/lib/statistiche/helpers.ts` |

---

## 🚀 Deploy

- **Automatico:** push su `main` → build e deploy Vercel.
- **Cron:** `vercel.json` esegue `/api/cron/auto-booking` ogni giorno alle 10:00 UTC.
- **Variabili:** configurate nel dashboard Vercel.
- **Migrazioni:** manuali, nel SQL Editor di Supabase.

---

## 🐛 Troubleshooting

| Problema | Soluzione |
|----------|-----------|
| RLS permission denied | Verificare login e ruolo; per letture admin usare RPC `SECURITY DEFINER` o service role |
| Prenotazione rifiutata | Controllare limite settimanale, chiusure del centro, pubblico dello slot |
| "Slot al completo" su ricorrente | Verificare che la migrazione 0066 sia applicata |
| Creazione utente fallisce | Verificare la migrazione 0064 |
| Email non arriva | Verificare le variabili Gmail OAuth (`GMAIL_*`) e `/admin/notifiche` |
| Statistiche non cambiano dopo SQL manuale | Lo script deve terminare con `commit` |

---

## 📚 Documentazione correlata

- [CHANGELOG.md](CHANGELOG.md) — note di rilascio
- [FEATURES.md](FEATURES.md) — funzionalità dettagliate
- [ADMIN_REPORTS.md](ADMIN_REPORTS.md) — statistiche e report admin
- [ROADMAP.md](ROADMAP.md) — lavori aperti
- [CLAUDE.md](CLAUDE.md) — setup per Claude Code
- [docs/](docs/) — analisi tecniche (sicurezza, performance, feedback, eliminazione utenti); documenti storici in [docs/archivio/](docs/archivio/)

---

## 📄 Licenza

Proprietà di Flavio Caloni concesso in uso gratuito a Fortitudo Tennistavolo ASD per uso privato dell'associazione.

## 📞 Contatti

- **Repository:** https://github.com/flaviocaloni/Fortitudo_Tennistavolo
- **Live:** https://fortitudo-tennistavolo.vercel.app
- **Email:** flavio.caloni@gmail.com

---

**Versione:** v1.3.0 (2026-11-30) • Ultimo aggiornamento: 2026-11-30
