# Eliminazione utenti — problema aperto

**Stato:** aperto. Non risolto. Nessuna modifica applicata.
**Data di tracciatura:** 2026-11-09

## Sintomo

Da `/admin/utenti` (e da `adminDeleteUser` in `src/lib/actions/users.ts`) l'eliminazione di un utente fallisce.
L'azione chiama `admin.auth.admin.deleteUser(userId)`, che cancella la riga in `auth.users`.
La cancellazione di `profiles` è in cascata, ma le tabelle che hanno una FK verso `profiles` senza `ON DELETE` bloccano l'operazione.

## Causa

Chiavi esterne verso `profiles(id)` senza `ON DELETE` (elenco dalla diagnosi, da ri-verificare prima di intervenire):

| Tabella | Colonna | Vincoli | Note |
|---|---|---|---|
| `bookings` | `cancelled_by` | nullable | cancellazione prenotazione da parte di un utente |
| `folders` | `created_by` | NOT NULL | |
| `folders` | `imported_by` | NOT NULL | |
| `folders` | `deleted_by` | nullable | |
| `championship_match_convocations` | `created_by_user_id` | — | |

Per verificare l'elenco completo prima di intervenire:

```sql
select
  tc.table_name, kcu.column_name, rc.delete_rule, c.is_nullable
from information_schema.referential_constraints rc
join information_schema.table_constraints tc
  on tc.constraint_name = rc.constraint_name
join information_schema.key_column_usage kcu
  on kcu.constraint_name = rc.constraint_name
join information_schema.columns c
  on c.table_name = tc.table_name and c.column_name = kcu.column_name
join information_schema.constraint_column_usage ccu
  on ccu.constraint_name = rc.unique_constraint_name
where ccu.table_name = 'profiles'
order by tc.table_name;
```

## Opzioni

**A. Migrazione con `ON DELETE SET NULL`**
- Rendere nullable le colonne NOT NULL (`folders.created_by`, `folders.imported_by`).
- Ricreare le FK con `on delete set null`.
- Pro: l'eliminazione funziona e lo storico resta (prenotazioni, cartelle).
- Contro: perdita dell'attribuzione (chi ha creato/annullato) per gli utenti eliminati.

**B. Blocco con messaggio**
- Prima della cancellazione verificare se l'utente ha righe collegate; se sì, mostrare un messaggio e non eliminare (suggerire la disattivazione, già disponibile).
- Pro: nessuna modifica allo schema, nessun dato alterato.
- Contro: non si può eliminare un utente con storico; si usa solo la disattivazione.

## Punti da decidere

- Quale opzione scegliere (A, B o combinazione).
- Se in A: le righe già legate a utenti da eliminare vanno ripulite (SET NULL) o lasciate come sono.
- Se si mantiene la disattivazione come unica via, rivedere il testo del pulsante "Elimina" in `/admin/utenti`.

## Riferimenti

- `src/lib/actions/users.ts` — `adminDeleteUser`
- `src/lib/actions/users.ts` — `adminToggleUserActive` (disattivazione, alternativa a eliminazione)
- Migrazioni precedenti con la FK su `profiles`: consultare le migrazioni che creano `folders`, `bookings`, `championship_match_convocations` (ricercare `references public.profiles`).
