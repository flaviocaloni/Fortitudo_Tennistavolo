# Archivio documenti di progettazione

Documenti archiviati il 2026-11-30 (v1.3.0), perché già realizzati oppure superati da scelte diverse. Sono conservati come storico e non descrivono necessariamente il comportamento attuale dell'app.

| Documento | Stato | Note |
|---|---|---|
| `EMAIL_DELIVERY_EXPLORATION.md` | Superato | Proponeva Resend e tabelle template; realizzato invece Gmail OAuth (`src/lib/services/email-sender.ts`, log in `notification_delivery`/`notification_audit`) |
| `EMAIL_DOMAIN_COMPARISON.md` | Fase 1 realizzata | Scelto Gmail; dominio dedicato + Resend non realizzati |
| `EMAIL_TEMPLATE_SYSTEM_DESIGN.md` | Non realizzato | Nessun editor template; un unico builder email nel codice. Utile come riferimento di stile |
| `EMAIL_ANALYSIS_REPORT.html` | Superato | Versione HTML dei tre documenti email |
| `PIZZA_TEST_PLAN.md` | Realizzato | Migrazioni 0053–0057, pagine `/admin/slot/pizza` e `/admin/statistiche/pizza` |
| `MIGRAZIONI_20260811.md` | Realizzato | Migrazioni 0015 e 0016 |
| `MEDICAL_CERTIFICATE.md` | Realizzato | Migrazione 0008; report in `/admin/statistiche/certificati` |
| `CUSTOM_MIGRATIONS.md` | Realizzato | Descrive solo 0028–0030 |
| `ANALISI_FILE_MANAGEMENT.html` | Superato | Gestione file / Google Drive realizzata (0044–0046) e poi rimossa il 30/9/2026 |
| `COME_APRIRE_PDF.md` | Superato | Istruzioni per il documento precedente |
