# Roadmap

## 📌 Versione attuale: 1.3.0

**Release:** 2026-11-30 · **Stato:** in produzione

Completato rispetto alla roadmap precedente:
- ✅ Auto-booking slot ricorrenti (cron giornaliero + esecuzione manuale superadmin)
- ✅ Notifiche presenze campionato (email + Telegram)
- ✅ Convocazioni e formazioni campionato
- ✅ Feedback utenti e FAQ per ruolo
- ✅ Statistiche allenamento ed eventi extra (beta)

Dettagli in [CHANGELOG.md](CHANGELOG.md).

---

## 🚧 Lavori aperti

### 0. Sicurezza: interventi residui
- **Cron auto-booking:** configurare la variabile `CRON_SECRET` su Vercel (Settings → Environment Variables, ambiente Production) e rifare il deploy. Senza, il cron giornaliero risponde 401 e l'auto-booking parte solo dal pulsante "Esegui ora" in `/sys/auto-booking`. Rinviato su decisione del 2026-12-01.
- **Da decidere (cambiano capacità dei ruoli):** limitare le azioni degli admin sugli account superadmin; rate limit sulle API FITET pubbliche; allineare i controlli che escludono il superadmin.
- **Pulizia DB (da confermare):** tabelle non più usate `admin_folders`, `admin_google_drive_files` (gestione file rimossa) e `bookings_backup_flavio_annullate` (backup manuale).

### 1. Notifiche email prenotazioni (priorità alta)
- **Stato:** bloccato sull'autorizzazione Gmail OAuth.
- Le notifiche campionato funzionano; mancano conferma prenotazione, reminder e promozione dalla lista d'attesa.

### 2. Eliminazione utenti (priorità alta)
- **Stato:** aperto. Le FK verso `profiles` senza `ON DELETE` bloccano la cancellazione.
- Analisi: [docs/eliminazione-utenti.md](docs/eliminazione-utenti.md).

### 3. Classifiche allenamento: slot potenziali sul calendario reale (priorità media)
- Oggi: slot potenziali = limite settimanale × settimane del periodo.
- Obiettivo: contare per settimana le occorrenze effettivamente prenotabili (chiusure, pubblico dello slot, date di validità) con tetto `min(limite, occorrenze)`.
- Uscita dalla beta di Classifiche allenamento ed Eventi extra.

### 4. Performance (priorità media)
- P1 completato; P2–P6 da valutare. Analisi: [docs/analisi-performance.md](docs/analisi-performance.md).

### 5. Test automatici (priorità bassa)
- Automatizzare con Playwright la checklist della skill `test-pagine-ruoli` per i quattro ruoli.

---

## 🔄 Manutenzione
- Aggiornamenti di sicurezza delle dipendenze
- Verifica periodica delle migrazioni applicate in produzione
- Monitoraggio Vercel e Supabase

---

## 📞 Feedback e priorità

- Dall'app: pagina `/feedback` (se attiva).
- Su GitHub: [issues](https://github.com/flaviocaloni/Fortitudo_Tennistavolo/issues) con label `enhancement`, `bug`, `question`.

---

**Ultimo aggiornamento:** 2026-11-30
