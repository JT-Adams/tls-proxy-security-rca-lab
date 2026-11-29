# RCA Runbook 02: API Burst Throttling (`429`) & Automated Fail2Ban IP Lockout

## 1. Incident Summary
Automated burst traffic against `POST /api/v1/auth/login` triggered Nginx rate limiting (`HTTP 429`), followed by an automated UFW firewall ban on ports `80,443` via Fail2Ban.

## 2. Diagnostic Triage & Log Evidence
* **Concurrent Burst Reproduction:** Firing 20 concurrent HTTPS requests allowed 6 initial requests through (`rate=5r/s burst=5 nodelay`) and throttled 14 requests with `HTTP 429`.
* **Intrusion Prevention Action:** Fail2Ban's `nginx-limit-req` jail parsed `/var/log/nginx/error.log` and inserted a temporary UFW block on port `443` (preserving SSH port `22` administrative access):
  * `2026-11-28 02:27:00,388 fail2ban.actions: NOTICE [nginx-limit-req] Ban 192.168.1.184`
  * `2026-11-28 02:29:00,715 fail2ban.actions: NOTICE [nginx-limit-req] Unban 192.168.1.184`

## 3. Resolution & Customer Lockout Recovery
* Verified ban status with `sudo fail2ban-client status nginx-limit-req` and `sudo ufw status numbered`.
* For legitimate customer false-positive lockouts, immediately restore access via:
  `sudo fail2ban-client set nginx-limit-req unbanip <CLIENT_IP>`
