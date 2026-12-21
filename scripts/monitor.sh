#!/bin/bash

set -u

PROJECT_DIR="$HOME/devops-endterm"
LOG_DIR="$PROJECT_DIR/logs"
LOG_FILE="$LOG_DIR/monitor.log"

mkdir -p "$LOG_DIR"

exec > >(tee -a "$LOG_FILE") 2>&1

echo "======================================"
echo "       SERVER HEALTH MONITOR"
echo "======================================"

echo "Timestamp: $(date)"
echo "Hostname: $(hostname)"
echo "Uptime: $(uptime -p)"

echo ""
echo "---------- CPU USAGE ----------"

read cpu user nice system idle iowait irq softirq steal _ < /proc/stat
total1=$((user + nice + system + idle + iowait + irq + softirq + steal))
idle1=$((idle + iowait))

sleep 1

read cpu user nice system idle iowait irq softirq steal _ < /proc/stat
total2=$((user + nice + system + idle + iowait + irq + softirq + steal))
idle2=$((idle + iowait))

total_diff=$((total2 - total1))
idle_diff=$((idle2 - idle1))

if [ "$total_diff" -gt 0 ]; then
    cpu_usage=$((100 * (total_diff - idle_diff) / total_diff))
else
    cpu_usage=0
fi

echo "CPU Usage: ${cpu_usage}%"

if [ "$cpu_usage" -gt 80 ]; then
    echo "WARNING: High CPU usage!"
fi

echo ""
echo "---------- MEMORY USAGE ----------"

memory_usage=$(free | awk '/Mem:/ {printf "%.0f", ($3/$2)*100}')
echo "Memory Usage: ${memory_usage}%"

if [ "$memory_usage" -gt 80 ]; then
    echo "WARNING: High memory usage!"
fi

echo ""
echo "---------- DISK USAGE ----------"

disk_usage=$(df / | awk 'NR==2 {gsub("%",""); print $5}')
echo "Disk Usage: ${disk_usage}%"

if [ "$disk_usage" -gt 80 ]; then
    echo "WARNING: High disk usage!"
fi

echo ""
echo "---------- SERVICE STATUS ----------"

for service in devops-app nginx ssh; do
    if systemctl is-active --quiet "$service"; then
        echo "$service: RUNNING"
    else
        echo "WARNING: $service is NOT RUNNING"
    fi
done

echo ""
echo "---------- APPLICATION HEALTH ----------"

if curl -fsS http://127.0.0.1/health; then
    echo ""
    echo "Application health check: PASSED"
else
    echo "WARNING: Application health check FAILED"
fi

echo ""
echo "Monitoring completed at $(date)"
echo "======================================"
