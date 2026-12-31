#!/usr/bin/env bash
# Application health checker: UP if the HTTP status is 2xx or 3xx, else DOWN
# Usage: ./app_health.sh [URL]
URL="${1:-https://localhost:8443}"
LOG=app_health.log

# -k accepts our self-signed certificate (testing only)
code=$(curl -k -s -o /dev/null -w '%{http_code}' --max-time 5 "$URL")

if [[ "$code" =~ ^[23] ]]; then
  status=UP; rc=0
else
  status=DOWN; rc=1
fi

echo "$(date '+%F %T') $URL is $status (HTTP $code)" | tee -a "$LOG"
exit $rc
