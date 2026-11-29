# TLS Reverse Proxy, Security Hardening & Database Outage RCA Lab

Hands-on Linux infrastructure troubleshooting lab built on a headless **Ubuntu Server** VM to simulate, diagnose, and document real-world **Tier 2 / Support Engineering** production incidents across a 3-tier architecture:

`Client (HTTPS/TLS 443)` ➔ `Nginx Reverse Proxy + UFW + Fail2Ban` ➔ `Internal REST API (127.0.0.1:3000)` ➔ `PostgreSQL (127.0.0.1:5432)`

## Architecture & Security Controls
* **TLS/SSL Edge Termination (`Nginx` + `OpenSSL`):** Terminates encrypted `TLSv1.2`/`TLSv1.3` traffic on TCP port `443`, enforces `HSTS`, `X-Content-Type-Options`, and `X-Frame-Options` headers, and forwards decrypted requests internally over loopback (`127.0.0.1:3000`).
* **Network & Intrusion Defense (`UFW` + `Fail2Ban`):** Locks down direct external access to internal ports (`3000`, `5432`) via `UFW` and enforces `5r/s` rate limiting (`HTTP 429`) paired with automated `Fail2Ban` firewall bans.
* **Database Administration & SQL Triage (`PostgreSQL`):** Diagnoses service/socket availability (`5432`) and executes relational `JOIN` audit queries across `users` and `api_audit_logs` via `psql`.

## Repository Contents
* [`configs/nginx-api-proxy.conf`](configs/nginx-api-proxy.conf) — Hardened HTTPS reverse-proxy configuration with rate limiting and upstream timeouts.
* [`configs/fail2ban-jail.local`](configs/fail2ban-jail.local) — Custom Fail2Ban jail configuration protecting `sshd` and Nginx `429` API bursts.
* [`scripts/health_check.sh`](scripts/health_check.sh) — Automated Bash health-check verifying `systemd` services, PostgreSQL TCP readiness, Nginx `/health` TLS endpoint, and Fail2Ban jail status.
* [`sql/support_triage.sql`](sql/support_triage.sql) — Relational schema, seed data, and support escalation queries isolating locked accounts and `4xx/5xx` API errors.
* [`runbooks/`](runbooks/) — Structured Root Cause Analysis (RCA) incident runbooks with real log evidence:
  1. [Reverse Proxy `502 Bad Gateway` & `504 Gateway Timeout` Triage](runbooks/01-nginx-502-504-reverse-proxy-triage.md)
  2. [API Burst Throttling (`429`) & Automated Fail2Ban Lockout](runbooks/02-api-rate-limit-and-fail2ban-lockout.md)
  3. [PostgreSQL Post-Update Outage & Audit Triage](runbooks/03-postgresql-post-update-outage.md)
