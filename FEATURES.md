# Features Dettagliate — Versione 1.3.0

Funzionalità in produzione, verificate sul codice al 2026-11-30. Il documento descrive solo ciò che esiste; i difetti noti sono segnalati come "Nota" e raccolti in fondo.

---

## 📋 Indice

1. [Autenticazione](#autenticazione)
2. [Gestione Stagioni](#gestione-stagioni)
3. [Slot e Calendario](#slot-e-calendario)
4. [Prenotazioni](#prenotazioni)
5. [Auto-booking](#auto-booking)
6. [Profilo Utente](#profilo-utente)
7. [Campionati](#campionati)
8. [Convocazioni e formazioni](#convocazioni-e-formazioni)
9. [Statistiche](#statistiche)
10. [FAQ e feedback](#faq-e-feedback)
11. [Notifiche](#notifiche)
12. [Amministrazione Utenti](#amministrazione-utenti)
13. [Area sistema (superadmin)](#area-sistema-superadmin)
14. [Audit Log e Storico](#audit-log-e-storico)
15. [Sicurezza e RLS](#sicurezza-e-rls)
16. [Difetti noti](#difetti-noti)

---

## Autenticazione

### Accesso

**Pagina:** `/login`

- Email + password (minimo 6 caratteri).
- "Continua con Google": visibile solo se il superadmin lo abilita in `/sys/google-oauth`.
- "Password dimenticata?" → `/account/reset-password` (email con link a `/account/password`).
- Dopo l'accesso si arriva al calendario. Logout con il pulsante "Esci" nella navbar.
- Cambio password dal profilo (`/account/password`).
- Tutte le pagine richiedono il login, tranne `/login`, `/privacy`, `/termini`, `/risultati` e le pagine di autenticazione.

### Creazione account

- Non c'è registrazione self-service: il login indica di contattare il club.
- L'admin crea gli account in `/admin/utenti` → "Registra nuovo utente": nome e cognome, email, password iniziale, profilo, limite settimanale (1–3). L'account è attivo subito (email già confermata).
- Un primo accesso con Google (se abilitato) crea il profilo come **Amatore** con limite 1.

### Ruoli

| Ruolo | Accesso |
|---|---|
| **Amatore** | Calendario, prenotazioni personali, profilo, statistiche personali, FAQ, feedback, campionato in consultazione |
| **Agonista** | Come amatore + "Le mie partite", dichiarazione presenze |
| **Admin** | Come agonista + area `/admin/*` |
| **Superadmin** | Tutto, incluse `/sys/*`; assegna i ruoli admin e superadmin |

- Amatore e agonista sono assegnati dall'admin.
- Admin e superadmin sono assegnabili solo da un superadmin, modificando il ruolo in `/admin/utenti`. In creazione l'account nasce comunque come amatore: il ruolo va impostato subito dopo.

---

## Gestione Stagioni

**Pagina:** `/admin/stagioni`

- **Nuova stagione:** nome (univoco), data inizio, data fine (la fine deve seguire l'inizio).
- **Modifica:** nome e date di ogni stagione.
- **Imposta come corrente:** una sola stagione corrente per volta.
- La stagione corrente determina il periodo navigabile del calendario e gli slot mostrati.
- Ogni slot appartiene a una stagione; la prenotazione eredita la stagione dello slot.
- Non sono previste disattivazione o eliminazione di una stagione.
- Nota: oggi le azioni sulle stagioni sono consentite solo al ruolo admin (il superadmin viene rediretto).

---

## Slot e Calendario

**Pagine:** `/calendario-pubblico` (utenti autenticati), `/admin/slot` (gestione).

### Tipi di slot (`/admin/slot/nuovo`)

Campi comuni: titolo, ora inizio/fine, destinatari (Misto, Agonisti, Amatori), posti minimi, posti massimi, note, stagione.

- **Ricorrente settimanale:** giorno della settimana, data inizio e fine di validità. Le occorrenze sono calcolate al volo, non salvate.
- **Extra / evento:** data evento, sede (opzionale), URL (opzionale).
- **Pizza:** data, numero partecipanti per prenotazione (1–5).

### Gestione

- `/admin/slot/ricorrenti`, `/admin/slot/eventi` (filtro future/passate/tutte), `/admin/slot/pizza`.
- Per ogni slot: modifica di tutti i campi, Disattiva/Riattiva, Elimina (definitiva, cancella anche le prenotazioni collegate). Eventi e pizza si possono **clonare**.
- Uno slot disattivato non compare più nel calendario.

### Chiusure del centro (`/admin/slot/chiusure`)

- Dal / Al (vuoto = un solo giorno) / Motivo; elenco con Elimina.
- Nel calendario i giorni chiusi mostrano "🔒 Centro chiuso — motivo".
- Le nuove prenotazioni (anche automatiche) in quei giorni sono rifiutate; quelle già presenti non vengono cancellate.

### Visibilità calendario (`/admin/slot/visibilita`)

- **Giorni di anticipo:** slot ricorrenti visibili da oggi per N giorni (1–365).
- **Settimana successiva dal sabato:** la settimana seguente si apre il sabato precedente.
- Eventi extra e serate pizza futuri sono sempre visibili.

### Calendario (`/calendario-pubblico`)

- Elenco per giorno, navigazione "Mese precedente / Mese successivo" entro la stagione corrente, da oggi in avanti.
- Ogni slot mostra titolo, orario, badge destinatari (e "Evento"), note, sede e link per gli eventi.
- Contatore `occupati/max`: cliccandolo si apre l'elenco partecipanti con contatori amatori/agonisti, tipologia colorata (amatori blu, agonisti rosso), sezioni Confermati e Lista d'attesa.
- Stato: "✓ Confermato" se è raggiunto il minimo, altrimenti "minimo N per confermare".
- Pulsanti: **Prenota**, **Prenota in overbooking** (ricorrenti e pizza pieni), **Partecipa** (eventi), **Completo** (evento pieno, disabilitato), **Cancella prenotazione**. Per la pizza si sceglie il numero di persone (1–5).
- Nei giorni con partite compare il riquadro **CAMPIONATO** (Casa/Trasferta, numero partite) con link a `/calendario-pubblico/campionato/[data]`, che mostra anche i convocati.
- `/calendario` è una vista equivalente riservata al superadmin; gli altri ruoli vengono rediretti a `/calendario-pubblico`.

---

## Prenotazioni

**Pagine:** `/calendario-pubblico` (prenotazione), `/prenotazioni` (personali), `/admin/prenotazioni` (admin).

### Prenotarsi

1. Da `/calendario-pubblico`, pulsante Prenota/Partecipa sullo slot.
2. La prenotazione è registrata subito; eventuali errori compaiono in un banner.

**Controlli (trigger `check_booking_valid`, migrazione 0066):**
- slot attivo e data coerente con lo slot;
- centro non chiuso ("Centro chiuso: motivo");
- destinatari compatibili con il ruolo ("Slot riservato agli agonisti/amatori");
- limite settimanale personale, solo per gli slot ricorrenti ("Limite settimanale raggiunto");
- capienza: evento pieno → "Slot al completo"; ricorrente o pizza pieno → prenotazione in overbooking;
- una sola prenotazione attiva per utente, slot e data.

Il ruolo admin è esente dai controlli su destinatari e limite.

### Le mie prenotazioni (`/prenotazioni`)

- **Prossime:** data, slot, orario, pulsante Cancella.
- **Storico:** pulsante "Visualizza storico (N)"; prenotazioni passate o cancellate con badge Completata/Cancellata.
- Le prenotazioni passate non si possono cancellare (solo l'admin).

### Overbooking e lista d'attesa

- Sugli slot ricorrenti e pizza pieni si può prenotare in overbooking: la prenotazione resta nella "Lista d'attesa" visibile nell'elenco partecipanti.
- Quando un confermato cancella, il primo in lista d'attesa (ordine di prenotazione) diventa confermato automaticamente (migrazione 0018). Non viene inviata alcuna notifica.
- Gli eventi non hanno lista d'attesa.

### Gestione admin (`/admin/prenotazioni`)

- Tabella delle prenotazioni **attive**: data evento, data registrazione, slot, utente, ruolo; colonne ordinabili.
- Filtri: data evento (da/a), data registrazione (da/a), slot, ruolo, utente (ricerca con selezione multipla).
- Azione: **Cancella** (oggi disponibile solo al ruolo admin).

---

## Auto-booking

**Pagine:** `/calendario/auto-booking` (utente), `/sys/auto-booking` (superadmin).

- Il superadmin abilita la funzione per singoli utenti.
- L'utente sceglie gli slot ricorrenti da prenotare in automatico.
- Il job (`src/lib/services/auto-booking-job.ts`) crea le prenotazioni su oggi + 30 giorni, senza duplicati.
- Esecuzione: cron Vercel giornaliero alle 10:00 UTC, oppure pulsante "Esegui ora" in `/sys/auto-booking` con riepilogo (utenti, create, già presenti, fallite, errori).
- Valgono le stesse regole di `check_booking_valid`: limite settimanale, chiusure, destinatari, overbooking.

---

## Profilo Utente

**Pagina:** `/profilo`

- **Dati account:** email, profilo (ruolo), limite settimanale, data di registrazione, ultimo accesso. Ruolo e limite sono assegnati dall'admin.
- **Nome visualizzato:** l'utente può modificare solo "Nome e cognome".
- **Certificato medico:** badge **Valido**, **Scade tra N gg** (entro 30 giorni), **Scaduto**, **Non inserito**, con data di scadenza. La data è gestita dall'admin in `/admin/utenti`.
- **Dati agonista** (solo agonisti): Campionato - Squadra, Girone, Serie (dalle squadre del campionato), numero tessera FITET (gestita dall'admin).
- Pulsanti **Cambia password** e **Auto-Booking** (se abilitato).
- Non ci sono preferenze di notifica personali: le notifiche si configurano in `/admin/notifiche`.

---

## Campionati

**Accesso:** utenti autenticati (consultazione); admin e superadmin (gestione).

### Pagine utente

- **`/campionato`:** campionato corrente con conteggi Squadre, Programmate, Completate. Link a Squadre, Classifica e Risultati, Calendario partite, Convocazioni; per gli agonisti anche "Le mie partite".
- **`/campionato/[id]/squadre`:** card per squadra (nome, serie, girone) → dettaglio.
- **`/campionato/[id]/squadra/[teamId]`:** stato squadra, giocatori (nome, ruolo, dal), prossime partite e partite passate con risultato.
- **`/campionato/[id]/classifica`:**
  - "Squadre - Link FITET": classifica, risultati e atleti dal portale FITET in finestra, più il PDF del calendario (serve il codice CAM della squadra);
  - "Classifica Squadre": posizione, squadra, serie, girone, partite, V, S, punti;
  - "Risultati Partite": data, squadra, risultato, avversario, tipo, punti.
- **`/campionato/[id]/calendario`:** tabella partite con filtri (squadra, avversario, serie, girone, tipo, casa/trasferta, stato); "Dettagli" apre una finestra con i giocatori e la loro presenza. L'agonista può indicare "Parteciperò" o "Rinuncia".
- **`/campionato/[id]/partita/[matchId]`:** dati partita, conteggio presenti/assenti, elenco presenze. L'agonista della squadra può confermare o rimuovere la presenza fino all'inizio della partita.
- **`/campionato/[id]/le-mie-partite`** (agonisti): partite delle proprie squadre con "Dichiara Presenza/Assenza".
- **`/risultati`** (beta): ricerca atleti FITET.

### Pagine amministrazione

- **`/admin/campionato`:** crea campionato (stagione, nome; uno per stagione), elenco con stato, "Imposta in corso", Modifica.
- **`/admin/campionato/[id]`:** stagione, nome, stato (Draft, Attivo, Chiuso); elenco squadre; schede Squadre, Partite, Formazioni.
- **`/admin/campionato/[id]/squadre`** → **`/squadre/[teamId]`:** modifica nome, serie (D3, D2, D1, A2, A1) e girone; Disattiva Squadra; aggiungi agonista; rimuovi giocatore.
- **`/admin/campionato/[id]/partite`:**
  - Crea partita: squadra, avversario, società avversaria, tipo (Singola, Andata, Ritorno), sede (Casa, Trasferta), data e ora, luogo, note.
  - Tabella ordinabile per colonna, con Gestisci ed Elimina.
  - Link a Formazioni, Import/Export, Classifica.
- **`/admin/campionato/[id]/partite/[matchId]`:**
  - **Risultato:** punteggio nostro e avversario (0–7), la somma deve essere 7; la partita passa a Completata e la classifica si ricalcola.
  - **Modifica Partita**, compreso l'indirizzo.
  - **Gestione Presenze:** Presente/Assente per giocatore (di default tutti presenti).
  - Colonna **Convoca** e formazioni (vedi sezione successiva).
- **`/admin/campionato/[id]/partite/import-export`:** export CSV di tutte le partite; import da CSV incollato (Squadra*, Avversario*, Data e Ora*, Tipo Gara, Sede, Luogo, Indirizzo, Società Avversaria, Note) con anteprima e controllo errori.
- **`/admin/campionato/[id]/classifica`:** stessa vista della classifica utente.

**Punti in classifica:** vittoria 7-0, 6-1, 5-2 → 3 punti; 4-3 → 2 punti; sconfitta → 0.

---

## Convocazioni e formazioni

**Pagine:** `/campionato/convocazioni` (utenti autenticati), dettaglio partita admin, `/admin/campionato/[id]/partite/formazioni`.

- **Convocazioni** per partita (tabella `championship_match_convocations`).
- Pagina convocazioni: prossima partita per squadra, ordinata per data e serie, con convocati e formazioni.
- **Formazioni** (`championship_match_lineups`): lettera A, B, C, Riserva 1 (R1), Riserva 2 (R2) e doppio; copia dalla partita precedente.
- Nomi di convocati e formazioni visibili agli utenti autenticati tramite RPC `SECURITY DEFINER`.
- Riepilogo convocazioni inviabile su Telegram dall'area admin.
- Impostazione **campionato corrente** con scorciatoia nell'area admin.

---

## Statistiche

### Statistiche personali

**Pagina:** `/statistiche`

- Filtro stagione (default la corrente, oppure "Tutte le stagioni").
- Card: **Questa settimana** (dall'inizio settimana in poi), **Questo mese**, **Anno**, **Cancellate** nell'anno.
- **Andamento mensile:** grafico a barre delle prenotazioni non cancellate per mese dell'anno in corso.

### Statistiche amministrative

**Pagina:** `/admin/statistiche` — hub con un box per sezione:

| Sezione | Pagina | Contenuto |
|---|---|---|
| 🏆 Classifiche allenamento (beta) | `/admin/statistiche/classifiche-allenamento` | % allenamento per utente sugli slot ricorrenti |
| 🎉 Eventi extra (beta) | `/admin/statistiche/eventi-extra` | Open day, tornei, pizzate |
| 📊 Riepilogo prenotazioni | `/admin/statistiche/prenotazioni` | Statistiche per utente, ricerca per nome |
| 🏥 Certificati medici | `/admin/statistiche/certificati` | Scadenze e stato |
| 📈 Grafico prenotazioni | `/admin/statistiche/booking-chart` | Trend per stagione e periodo |
| 🍕 Statistiche pizza | `/admin/statistiche/pizza` | Slot, prenotazioni, partecipanti |
| 📋 Riepilogo convocazioni | `/admin/statistiche/convocazioni` | Convocazioni per periodo e squadra |

**Classifiche allenamento (beta):**
- Filtri: periodo (default inizio stagione corrente → oggi), tipologia (amatori/agonisti), uno o più utenti.
- Solo prenotazioni su slot ricorrenti; le annullate non contano come allenamento.
- Slot potenziali = limite settimanale × settimane del periodo; % allenamento = allenamenti / slot potenziali (può superare 100% con overbooking).
- Semaforo sulla %: rosso < 50, giallo 50–79, verde ≥ 80.
- Tutte le colonne sono ordinabili (clic sull'intestazione, secondo clic inverte).
- Grafici: andamento mensile e distribuzione utenti per fascia (< 50, 50–79, 80–94, ≥ 95%).
- Stampa / PDF su A4 verticale con layout desktop, colori e grafici.

**Eventi extra (beta):** riepilogo per categoria (open day e torneo riconosciuti dal titolo, pizzata = slot PIZZA) e tabella eventi con partecipanti, capienza, % riempimento, annullate e overbooking.

Dettagli in [ADMIN_REPORTS.md](ADMIN_REPORTS.md).

---

## FAQ e feedback

### FAQ
**Pagina:** `/faq` — domande e risposte filtrate per ruolo, incluse le voci su feedback e riserve R1/R2.

### Feedback utenti
**Pagine:** `/feedback` (utente), `/admin/feedback` e `/admin/feedback/configurazione` (admin).
- Pollice su/giù con nota facoltativa, tramite widget.
- Categorie: Bug, Risultato inatteso, Suggerimento, Altro (classificazione automatica per parole chiave, modificabile dall'admin).
- Stati: Nuovo, Visto, Risolto, Archiviato (archiviati nascosti di default).
- Limite di 10 feedback all'ora per utente.
- Notifica Telegram configurabile: disattiva, solo negativi, tutti.
- La funzione è **disattiva di default** e si attiva dalla configurazione admin.

---

## Notifiche

**Pagine:** `/admin/notifiche`, `/admin/campionato-notifiche`.

- **Rimozione presenza campionato:** email (Gmail) e Telegram ai destinatari configurati.
- **Prenotazione evento:** codice presente, invio email in attesa della configurazione Gmail OAuth (vedi `DEVELOPMENT_STATUS_NOTIFICHE.md`).
- Canali attivabili e messaggio di prova Telegram dall'area admin.

---

## Amministrazione Utenti

**Pagina:** `/admin/utenti` (admin e superadmin)

### Panoramica e ricerca
- Card con il numero di Admin, Agonisti e Amatori (cliccabili come filtro) e la suddivisione per limite settimanale.
- Ricerca per nome o email. L'elenco compare dopo una ricerca o un clic su una card.

### Scheda utente
- Nome, email, provider di accesso, "email non confermata", "Accesso disattivato", data di registrazione, ultimo accesso, badge certificato.
- Campi modificabili: nome, email, ruolo, limite settimanale (1–3), scadenza certificato; per gli agonisti anche la tessera FITET. Squadra, girone e serie sono in sola lettura (vengono dalle squadre del campionato).
- Solo il superadmin può assegnare i ruoli admin e superadmin.

### Azioni
- **Imposta password** (minimo 6 caratteri) e **Invia reset password**.
- **Disattiva / Riattiva accesso:** blocca il login su Supabase Auth e imposta `is_active`; i dati restano.
- **Elimina utente:** casella di conferma obbligatoria; non si può eliminare il proprio account. Oggi l'eliminazione fallisce per vincoli di chiave esterna ([docs/eliminazione-utenti.md](docs/eliminazione-utenti.md)): usare la disattivazione.
- **Registra nuovo utente:** vedi [Autenticazione](#autenticazione).

---

## Area sistema (superadmin)

**Pagine:** `/sys`, `/sys/auto-booking`, `/sys/google-oauth`. Accesso solo superadmin (`src/app/sys/layout.tsx`).
- Esecuzione manuale del job auto-booking.
- Abilitazione del login con Google (pulsante "Continua con Google" nella pagina di login).
- Il superadmin può assegnare i ruoli admin e superadmin e modificare il limite settimanale (migrazione 0063).

---

## Audit Log e Storico

Non esiste una pagina di consultazione. Il database registra automaticamente, tramite trigger:

- `booking_history`: creazione, cancellazione e modifica delle prenotazioni, con autore e data;
- `championship_audit`, `championship_team_audit`, `championship_team_player_audit`, `championship_match_audit`: modifiche a campionati, squadre, giocatori e partite;
- `championship_attendance_history`: cambi di presenza;
- `notification_audit`: modifiche alla configurazione delle notifiche.

Le modifiche ai profili (ruolo, certificato, tessera) non sono tracciate.

---

## Sicurezza e RLS

- **profiles:** ogni utente legge e aggiorna solo il proprio profilo; ruolo e limite sono protetti da trigger (solo admin e superadmin). I nomi di partecipanti, giocatori e convocati arrivano tramite RPC `SECURITY DEFINER`.
- **bookings:** l'utente vede e gestisce le proprie prenotazioni; i conteggi arrivano da `slot_occupancy`, i nomi da `get_slot_participants`.
- **training_slots, club_closures, seasons, app_settings, campionati, squadre, partite, classifica:** lettura per utenti autenticati, scrittura per admin.
- Le policy di scrittura controllano il ruolo `admin`: diverse pagine admin usano il client **service role** (solo lato server).
- Pagine protette: `/admin/*` (admin e superadmin), `/sys/*` (solo superadmin); il middleware rimanda al login chi non è autenticato.

---

## Difetti noti

Emersi durante la verifica del documento; non ancora corretti.

- Il superadmin è trattato come utente normale in alcuni punti che controllano `role = 'admin'` esatto: azioni stagioni, cancellazione da `/admin/prenotazioni`, esenzioni di `check_booking_valid`, policy RLS di scrittura usate dal client di sessione.
- Creando un utente con ruolo Admin o Superadmin, l'account nasce amatore (`handle_new_user` accetta solo agonista/amatore): il ruolo va corretto dopo.
- `createMatch` non salva il campo "Indirizzo" inserito in creazione; si salva modificando la partita.
- Il box "La tua squadra" in `/campionato` confronta `profiles.squadra` (nome) con l'id squadra: probabilmente non compare mai (da verificare).
- La card "Questa settimana" in `/statistiche` include anche le prenotazioni future oltre la settimana corrente.
- Un admin che salva la scheda di un superadmin potrebbe declassarlo, perché l'opzione superadmin non è nella tendina dell'admin (da verificare).
- Eliminazione utenti bloccata da vincoli di chiave esterna.

---

## Versione Info

- **Versione:** 1.3.0
- **Release Date:** 2026-11-30
- **Status:** In produzione

Vedi [ROADMAP.md](ROADMAP.md) per i lavori aperti.
