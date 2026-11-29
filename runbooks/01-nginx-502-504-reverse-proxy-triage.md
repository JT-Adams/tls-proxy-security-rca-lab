# RCA Runbook 01: Reverse Proxy `502 Bad Gateway` & `504 Gateway Timeout` Triage

## 1. Incident Summary
Clients connecting to `https://api-server.local` over TLS (`443`) received intermittent `502 Bad Gateway` and `504 Gateway Timeout` errors while Nginx remained healthy at the edge.

## 2. Diagnostic Triage & Root Cause Evidence
* **Edge Verification:** `systemctl status nginx` and `curl -ik https://localhost/health` confirmed Nginx TLS termination on port `443` was healthy.
* **Scenario A — `502 Bad Gateway` (Upstream Unreachable):**
  * `sudo ss -tulnp | grep 3000` showed no process listening on internal port `3000`.
  * `/var/log/nginx/error.log` recorded:
    `2026/11/26 02:58:43 [error] 58070#58070: *27 connect() failed (111: Connection refused) while connecting to upstream, client: 192.168.1.144, server: api-server.local, request: "GET / HTTP/1.1", upstream: "http://127.0.0", host: "api-server.local"`
* **Scenario B — `504 Gateway Timeout` (Upstream Latency Exceeded Read Timeout):**
  * Upstream `/api/v1/analytics` required `3000ms` to respond while `proxy_read_timeout` was set to `1s`.
  * `/var/log/nginx/error.log` recorded:
    `upstream timed out (110: Connection timed out) while reading response header from upstream`

## 3. Resolution & Prevention
1. Restarted the upstream API service cleanly under non-root ownership and verified `127.0.0.1:3000` socket binding.
2. Tuned `proxy_read_timeout 10s;` in `/etc/nginx/sites-available/api-proxy`, validated with `sudo nginx -t`, and reloaded cleanly via `sudo systemctl reload nginx`.
3. Enforced `UFW` firewall rules restricting external access strictly to `22/tcp`, `443/tcp`, and `5353/udp` so clients cannot bypass the reverse proxy.
