#!/bin/bash

# Wisecow Application Health Checker

URL="https://wisecow.local/"
LOG_DIR="logs"
LOG_FILE="$LOG_DIR/application-health.log"

mkdir -p "$LOG_DIR"

TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')

# Check HTTPS endpoint and measure response time
RESULT=$(curl -k -sS -o /dev/null \
    -w "%{http_code} %{time_total}" \
    --connect-timeout 5 \
    --max-time 15 \
    --resolve wisecow.local:443:127.0.0.1 \
    "$URL" 2>/dev/null)

CURL_STATUS=$?

HTTP_CODE=$(echo "$RESULT" | awk '{print $1}')
RESPONSE_TIME=$(echo "$RESULT" | awk '{print $2}')

HTTP_CODE=${HTTP_CODE:-000}
RESPONSE_TIME=${RESPONSE_TIME:-0}

if [ "$CURL_STATUS" -eq 0 ] && [ "$HTTP_CODE" = "200" ]; then
    STATUS="HEALTHY"
    MESSAGE="Wisecow application is responding successfully."
    EXIT_CODE=0
else
    STATUS="UNHEALTHY"
    MESSAGE="Wisecow application is unavailable or returned an unexpected HTTP status."
    EXIT_CODE=1
fi

{
    echo "=========================================="
    echo "     APPLICATION HEALTH CHECK"
    echo "=========================================="
    echo "Timestamp: $TIMESTAMP"
    echo "Application URL: $URL"
    echo "HTTP Status Code: $HTTP_CODE"
    echo "Response Time: ${RESPONSE_TIME} seconds"
    echo "Application Status: $STATUS"
    echo "Message: $MESSAGE"
    echo "=========================================="
} | tee -a "$LOG_FILE"

exit "$EXIT_CODE"
