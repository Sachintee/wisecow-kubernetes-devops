#!/bin/bash

# System Health Monitoring Script

LOG_DIR="logs"
LOG_FILE="$LOG_DIR/system-health.log"

mkdir -p "$LOG_DIR"

{
    echo "=========================================="
    echo "       SYSTEM HEALTH MONITOR"
    echo "=========================================="
    echo "Date: $(date)"
    echo "Hostname: $(hostname)"
    echo "Uptime: $(uptime -p)"
    echo

    echo "---------- CPU USAGE ----------"
    top -bn1 | grep "Cpu(s)" || mpstat 1 1 2>/dev/null

    echo
    echo "---------- MEMORY USAGE ----------"
    free -h

    echo
    echo "---------- DISK USAGE ----------"
    df -h /

    echo
    echo "---------- TOP 5 CPU PROCESSES ----------"
    ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -n 6

    echo
    echo "System health check completed."
    echo "=========================================="

} | tee -a "$LOG_FILE"
