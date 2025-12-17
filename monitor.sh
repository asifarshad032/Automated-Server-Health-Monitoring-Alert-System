#!/bin/bash

# Server Health Monitoring Script with Email Alerts

# Thresholds
CPU_THRESHOLD=80
MEM_THRESHOLD=80
DISK_THRESHOLD=90

# Services
SERVICES=("apache2" "mysql")

# Alert Email
ALERT_EMAIL="your-email@example.com"

# Log directory
LOG_DIR="/home/$USER/monitor_logs"
mkdir -p "$LOG_DIR"
LOG_FILE="$LOG_DIR/monitor_$(date +%F).log"

echo "-----------------------------" >> $LOG_FILE
echo "Health check started at $(date)" >> $LOG_FILE

# CPU Usage
CPU_USAGE=$(top -bn1 | grep "Cpu(s)" | awk '{print int($2 + $4)}')
echo "CPU Usage: $CPU_USAGE%" >> $LOG_FILE
if [ $CPU_USAGE -ge $CPU_THRESHOLD ]; then
    echo "Warning: CPU usage exceeded threshold!" >> $LOG_FILE
    echo "CPU usage is at $CPU_USAGE% on server $(hostname)" | mail -s "Server Alert: CPU High" $ALERT_EMAIL
fi

# Memory Usage
MEM_USAGE=$(free | awk '/Mem/ {printf("%d"), $3/$2*100}')
echo "Memory Usage: $MEM_USAGE%" >> $LOG_FILE
if [ $MEM_USAGE -ge $MEM_THRESHOLD ]; then
    echo "Warning: Memory usage exceeded threshold!" >> $LOG_FILE
    echo "Memory usage is at $MEM_USAGE% on server $(hostname)" | mail -s "Server Alert: Memory High" $ALERT_EMAIL
fi

# Disk Usage
DISK_USAGE=$(df / | tail -1 | awk '{print $5}' | sed 's/%//')
echo "Disk Usage: $DISK_USAGE%" >> $LOG_FILE
if [ $DISK_USAGE -ge $DISK_THRESHOLD ]; then
    echo "Warning: Disk usage exceeded threshold!" >> $LOG_FILE
    echo "Disk usage is at $DISK_USAGE% on server $(hostname)" | mail -s "Server Alert: Disk High" $ALERT_EMAIL
fi

# Service Monitoring
for service in "${SERVICES[@]}"; do
    systemctl is-active --quiet $service
    if [ $? -ne 0 ]; then
        echo "Service $service is DOWN!" >> $LOG_FILE
        echo "Service $service is DOWN on server $(hostname)" | mail -s "Server Alert: $service DOWN" $ALERT_EMAIL
    else
        echo "Service $service is running" >> $LOG_FILE
    fi
done

echo "Health check finished at $(date)" >> $LOG_FILE

# Cleanup old logs
find "$LOG_DIR" -type f -mtime +7 -exec rm {} \;


