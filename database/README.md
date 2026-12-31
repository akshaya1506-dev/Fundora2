# Fundora Database

SQLite schema and seed files for the Fundora application.

## Files
- `schema.sql` — Tables for users, accounts, categories, transactions, and budgets.
- `seed.sql` — Default income and expense categories.

## Initialize Local Database
```powershell
sqlite3 database/fundora.db ".read database/schema.sql"
sqlite3 database/fundora.db ".read database/seed.sql"
```
