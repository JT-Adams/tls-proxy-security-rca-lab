# RCA Runbook 03: PostgreSQL Post-Update Connection Outage & Audit Triage

## 1. Incident Summary
Following simulated OS maintenance, application database connectivity failed on `127.0.0.1:5432` while customer support needed to audit locked user accounts and HTTP `4xx/5xx` API failures.

## 2. Diagnostic Triage & Evidence
* **Connectivity Probe:** `pg_isready -h 127.0.0.1 -p 5432` returned `127.0.0.1:5432 - no response`, and `sudo ss -tulnp | grep 5432` confirmed no active listener.
* **Database Server Log (`/var/log/postgresql/postgresql-*-main.log`):**
  * `2026-11-29 03:38:41.362 UTC [4763] LOG: received fast shutdown request`
  * `2026-11-29 03:38:41.374 UTC [4763] LOG: database system is shut down`
* **Customer Audit Query (`psql`):** Joined `users` and `api_audit_logs` on `user_id` (`WHERE account_status = 'locked' OR http_status >= 400`) to isolate locked account `user_id = 102` (`bob_builder`, `401`/`429` login failures) and `user_id = 103` (`carol_opsec`, `504` timeout).

## 3. Resolution & Prevention
1. Started PostgreSQL via `sudo systemctl start postgresql` and verified readiness with `pg_isready -h 127.0.0.1 -p 5432` (`accepting connections`).
2. Integrated `pg_isready` and `systemctl is-active postgresql` into `scripts/health_check.sh` for single-command full-stack verification.
