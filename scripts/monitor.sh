#!/bin/bash

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
mkdir -p "$PROJECT_DIR/logs"

LOG_FILE="$PROJECT_DIR/logs/monitor.log"

# Display output and save it in a log file
exec > >(tee -a "$LOG_FILE") 2>&1

CPU_THRESHOLD=80
RAM_THRESHOLD=80
DISK_THRESHOLD=80

echo ""
echo "======================================"
echo "       SERVER HEALTH MONITOR"
echo "======================================"

echo "Date: $(date)"
echo "Hostname: $(hostname)"
echo "Uptime: $(uptime -p)"

echo ""
echo "---------- SERVICE STATUS ----------"

check_service() {
    if systemctl is-active --quiet "$1"; then
        echo "$1 : RUNNING"
    else
        echo "WARNING: $1 : NOT RUNNING"
    fi
}

check_service devops-app
check_service nginx
check_service ssh

echo ""
echo "---------- CPU USAGE ----------"

read -r cpu user nice system idle iowait irq softirq steal rest < /proc/stat

idle1=$((idle + iowait))
total1=$((user + nice + system + idle + iowait + irq + softirq + steal))

sleep 1

read -r cpu user nice system idle iowait irq softirq steal rest < /proc/stat

idle2=$((idle + iowait))
total2=$((user + nice + system + idle + iowait + irq + softirq + steal))

CPU_USAGE=$(awk -v t1="$total1" -v t2="$total2" \
-v i1="$idle1" -v i2="$idle2" \
'BEGIN {
    if (t2 == t1) print 0;
    else printf "%.0f", (1-(i2-i1)/(t2-t1))*100
}')

echo "CPU Usage: $CPU_USAGE%"

echo ""
echo "---------- MEMORY USAGE ----------"

RAM_USAGE=$(free -b | awk '/Mem:/ {
    printf "%.0f", (1-$7/$2)*100
}')

echo "RAM Usage: $RAM_USAGE%"

echo ""
echo "---------- DISK USAGE ----------"

DISK_USAGE=$(df -P / | awk 'NR==2 {
    gsub("%","",$5);
    print $5
}')

echo "Disk Usage: $DISK_USAGE%"

echo ""
echo "---------- THRESHOLD WARNINGS ----------"

check_threshold() {
    if (( $2 > $3 )); then
        echo "WARNING: $1 usage is above $3%!"
    else
        echo "$1 usage is NORMAL."
    fi
}

check_threshold CPU "$CPU_USAGE" "$CPU_THRESHOLD"
check_threshold RAM "$RAM_USAGE" "$RAM_THRESHOLD"
check_threshold DISK "$DISK_USAGE" "$DISK_THRESHOLD"

echo ""
echo "---------- APPLICATION HEALTH ----------"

HTTP_STATUS=$(curl -s -o /dev/null -w "%{http_code}" \
--max-time 5 http://127.0.0.1/health)

if [ "$HTTP_STATUS" = "200" ]; then
    echo "Application Health: HEALTHY"
else
    echo "WARNING: Application Health: FAILED (HTTP $HTTP_STATUS)"
fi

echo ""
echo "======================================"
echo "       MONITORING COMPLETED"
echo "======================================"
echo "Log saved at: $LOG_FILE"
echo "======================================"
