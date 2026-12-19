---
description: "SQL Server (T-SQL) query safety, performance, and naming conventions."
applyTo: "**/*.sql"
---

- Schema & Naming: use schema prefixes for permanent objects (e.g., `dbo.TableName`); match existing casing conventions.
- Safety: treat `DELETE`, `UPDATE`, and `DROP` as destructive; require an explicit scope and transaction guard unless the project-specific migration or DDL workflow defines a different approved guard.
- Performance: avoid `SELECT *`; ensure `WHERE`/`JOIN` predicates are sargable (no function calls on indexed columns); prefix Unicode strings with `N''` to prevent index scans.
- Idempotency: make migration and DDL scripts idempotent when the project workflow requires reruns (`IF NOT EXISTS(...)`, `IF OBJECT_ID(...) IS NOT NULL`).
