# Analisi: sistema di feedback utenti

Stato: implementato in v1.3.0 (migrazione 0062, `/feedback`, `/admin/feedback`). Documento di analisi originale, conservato come riferimento.

## 1. Obiettivo

- Gli utenti lasciano un feedback da qualsiasi pagina: pollice su / giù + nota facoltativa.
- Gli admin riepilogano i feedback, li categorizzano e individuano bug o risultati inattesi.
- Notifica su Telegram per i nuovi feedback.
- Funzionalità attivabile/disattivabile dal pannello admin, con pagina di configurazione dedicata.
- Valutare risposte automatiche in chat.

## 2. Punto di ingresso per l'utente

### Opzione A: pagina dedicata `/feedback`
- Pro: semplice, nessun impatto sul layout, facile da testare.
- Contro: l'utente deve sapere che esiste e andarci; il feedback perde il contesto della pagina dove è nato.

### Opzione B: icona flottante su ogni pagina (stile chat)
- Pro: feedback contestuale (la pagina è registrata automaticamente), massima visibilità, pattern noto agli utenti.
- Contro: occupa spazio su mobile, può coprire pulsanti (es. pagine con tabelle, modal FITET); va montata in `src/app/layout.tsx` e deve leggere lo stato on/off senza rallentare le pagine.

### Raccomandazione
**Icona flottante (B) che apre un pannello laterale/modal**, con link in navbar a una pagina `/feedback` solo per l'elenco "I miei feedback" (opzionale in fase 2).
- Il pannello registra: `page_path`, `rating` (+1/-1), `note` (opzionale, max ~500 caratteri), `user_id`, `created_at`, user agent (solo ampiezza schermo, non dati personali).
- Su mobile: pulsante piccolo, sopra la navbar inferiore se presente; spazio a `pb-20` nelle pagine con tabelle.

## 3. Modello dati

Tabella `feedback` (migrazione nuova):
- `id`, `created_at`, `user_id` (nullable se si decide di ammettere feedback anonimi, sconsigliato)
- `page_path`, `rating` (`1` / `-1`), `note`
- `category` (`BUG`, `UNEXPECTED`, `SUGGESTION`, `OTHER`, nullable = da classificare)
- `status` (`NEW`, `REVIEWED`, `RESOLVED`, `DISMISSED`), `admin_note`, `reviewed_by`, `reviewed_at`

RLS:
- INSERT: utenti autenticati, solo con il proprio `user_id`.
- SELECT / UPDATE: solo admin (stesso pattern delle convocazioni 0058).

Configurazione: due opzioni, entrambe già presenti nel progetto:
- `app_settings` (come `calendar_visibility_mode`): chiavi `feedback_enabled`, `feedback_telegram_enabled`, `feedback_notify_mode` (`ALL` | `NEGATIVE_ONLY` | `DAILY_DIGEST`).
- `notification_configs` con un nuovo `notification_code` `FEEDBACK_RECEIVED`: riuso della pagina `/admin/notifiche` e dell'audit log. **Favorisco questa**, perché la gestione notifiche esiste già e ha lo storico delle modifiche.

## 4. Riepilogo e categorizzazione (pannello admin)

Pagina `/admin/feedback`:
- Contatori: totale, pollici giù, da classificare, ultimi 7 giorni.
- Filtri: pagina, rating, categoria, stato, periodo.
- Azioni: cambio categoria/stato, nota admin, "segna come bug".

Evidenziazione automatica (regole semplici, nessun modello AI in prima fase):
- **Bug probabile**: pollice giù con nota che contiene parole chiave (es. "errore", "non funziona", "bianco", "invalid", "500").
- **Risultato inatteso**: stessa pagina con 3+ pollici giù in 7 giorni.
- **Da classificare**: tutti i nuovi feedback senza categoria.

Classificazione con AI (fase 2, opzionale): riassunto e categoria automatica con l'API Claude. Costi bassi per volumi piccoli, ma richiede una scelta sulla privacy (le note finiscono presso un provider esterno) e un controllo umano sempre attivo.

## 5. Notifiche Telegram

- Riuso di `sendNotificationTelegram` / `sendConvocationsSummaryToTelegram` (`src/lib/services/telegram-sender.ts`): stesso bot, messaggio formattato con pagina, voto, nota troncata e link al pannello admin.
- Modalità configurabili:
  - **Ogni feedback**: adatto a pochi feedback, rischia spam.
  - **Solo pollici giù**: meno rumore, consigliato come default.
  - **Digest giornaliero** (cron Vercel già presente in `vercel.json`): un solo messaggio con i nuovi feedback del giorno.
- Canale: valutare un chat ID dedicato per i feedback, separato dalle notifiche prenotazioni/campionato.
- Privacy: il messaggio non deve includere dati personali oltre al nome del mittente, se previsto; meglio nessun nome, solo ID interno.

## 6. Risposte automatiche in chat

Tre livelli possibili:

1. **Conferma di ricezione** (consigliata subito): "Grazie, feedback ricevuto". Solo testo fisso, zero rischi, nessun costo.
2. **Risposte predefinite (FAQ)**: a seconda di parole chiave nella nota suggerire una risposta (es. "come prenoto" → link alla guida). Regole gestite dall'admin nel pannello. Basso rischio, utile per i problemi ricorrenti.
3. **Risposta generata con AI**: più flessibile, ma richiede una base di conoscenza, costi per richiesta, latenza, rischio di risposte errate su regole di prenotazione o convocazioni. **Sconsigliata senza una fase di test controllata.**

Raccomandazione: fase 1 solo conferma di ricezione; fase 2 FAQ configurabili; l'AI solo dopo una valutazione separata.

## 7. Modalità di risposta alla segnalazione

Come l'admin risponde all'utente che ha lasciato il feedback.

### Opzione A: solo stato (nessuna risposta diretta)
- L'utente non vede nulla dopo l'invio: l'admin cambia solo lo stato (`REVIEWED`, `RESOLVED`).
- Pro: zero lavoro extra, zero rischi di contenuti sbagliati.
- Contro: l'utente non sa se è stato letto; con pochi feedback la fiducia cala.

### Opzione B: risposta in-app (thread)
- L'admin scrive una risposta dal pannello `/admin/feedback`; l'utente la vede in "I miei feedback" (pagina `/feedback`) e sull'icona flottante (badge "1 risposta nuova").
- Tabella `feedback_replies` (`feedback_id`, `author_id`, `body`, `created_at`), RLS: l'autore del feedback legge solo i propri, l'admin legge e scrive tutto.
- Pro: canale unico, nessuna dipendenza esterna, storico completo, l'utente non deve uscire dall'app.
- Contro: l'utente deve tornare nell'app per leggere; serve una pagina e un badge in più.

### Opzione C: notifica email all'utente
- Email con la risposta e un link alla pagina del feedback.
- Pro: l'utente viene raggiunto anche senza entrare nell'app.
- Contro: l'invio email dipende da Gmail OAuth, che nelle note di progetto risulta ancora bloccato (Parte A notifiche). Richiede anche il consenso dell'utente alle email di servizio.

### Opzione D: risposta via Telegram all'utente
- Non fattibile senza un collegamento account ↔ chat Telegram, che oggi non esiste. Il canale Telegram attuale è un gruppo/canale per gli admin, non per i singoli utenti.

### Opzione E: risposta pubblica (come commento visibile a tutti)
- Pro: utile per problemi ricorrenti, riduce domande duplicate.
- Contro: espone pagine e problemi interni agli altri utenti; da evitare per i bug non ancora risolti.

### Raccomandazione
- **Fase 1:** opzione A + B, cioè stato e risposta in-app. Nessuna dipendenza esterna, nessun costo.
- **Fase 2:** badge di risposta non letta sull'icona flottante; email solo dopo la sistemazione di Gmail OAuth (opzione C).
- Escludere D; usare E solo per FAQ già configurate (sezione 6).

## 8. Pro e contro complessivi

**Pro**
- Feedback contestuale e pochi attriti per l'utente.
- Riuso di infrastruttura già presente (Telegram, notification_configs, RLS, app_settings).
- Segnali precoci di bug in produzione senza aspettare segnalazioni a voce.

**Contro**
- Spam e abuso: serve un rate limit (es. max 10 feedback/ora per utente).
- Dati personali nelle note: definire una retention (es. cancellazione dopo 12 mesi) e informativa privacy.
- Icona flottante: impatto su mobile e possibili conflitti con modal e tabelle.
- Più superficie da testare su tutte le pagine.

## 9. Piano suggerito

1. **Fase 1**: tabella e RLS, icona flottante con voto + nota, conferma di ricezione, pagina admin base (elenco, filtri, stato), risposta in-app (thread), toggle e configurazione in `/admin/notifiche`.
2. **Fase 2**: notifiche Telegram (modalità pollici giù / digest), evidenziazione automatica bug e risultati inattesi, badge risposta non letta.
3. **Fase 3**: FAQ automatiche configurabili, email di risposta dopo la sistemazione di Gmail OAuth, eventuale classificazione AI dopo valutazione privacy.

## 10. Domande aperte

- Feedback anonimi ammessi o solo utenti loggati? (consigliato: solo loggati)
- Chat ID Telegram dedicato per i feedback?
- Retention delle note: quanti mesi?
- Notifica per ogni feedback, solo pollici giù, o digest giornaliero?
- Risposta in-app come unico canale in fase 1, o serve subito anche l'email?
