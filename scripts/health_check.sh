#!/usr/bin/env bash
set -euo pipefail

echo "=========================================="
echo " 3-Tier Edge Proxy & Database Health Check"
echo " Timestamp (UTC): $(date -u '+%Y-%m-%d %H:%M:%S')"
echo "=========================================="

check_service() {
    local svc="$1"
    if systemctl is-active --quiet "$svc"; then
        echo "[PASS] Service '$svc' is active (running)"
    else
        echo "[FAIL] Service '$svc' is NOT running!"
    fi
}

check_service "nginx"
check_service "fail2ban"
check_service "postgresql"

if pg_isready -h 127.0.0.1 -p 5432 > /dev/null 2>&1; then
    echo "[PASS] PostgreSQL accepting TCP connections on 127.0.0.1:5432"
else
    echo "[FAIL] PostgreSQL unreachable on 127.0.0.1:5432"
fi

HTTP_CODE=$(curl -sk -o /dev/null -w "%{http_code}" https://localhost/health || echo "000")
if [ "$HTTP_CODE" = "200" ]; then
    echo "[PASS] Nginx HTTPS edge /health returned HTTP 200"
else
    echo "[FAIL] Nginx HTTPS edge /health returned HTTP $HTTP_CODE"
fi

echo "------------------------------------------"
sudo fail2ban-client status nginx-limit-req | grep -E "Currently banned|Total failed"
echo "=========================================="
