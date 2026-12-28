#! /bin/bash
####################################################
# system health monitoring dashboard using shell script
# author: @sairam
# date  : 28/12/2026
# this script is used to monitor the system health of a linux server and display the results in a dashboard format and send error to log file if it exceed thresholds
# the script will display the following information:
# - CPU usage
# - Memory usage
# - Disk usage
# - Running process
# script usage: ./system_health_monitoring.sh
####################################################
set -euo pipefail

#script name
readonly SCRIPT_NAME=system_health_monitoring
readonly LOG_FILE="/var/log/system_health_monitoring.log"

log=/var

#finds current cpu,memory,disk usage and assign them to variables
cpu_usage=$(top -bn1 | grep "Cpu(s)" | sed "s/.*, *\([0-9.]*\)%* id.*/\1/" | awk '{print 100 - $1}')
memory_usage=$(free | grep Mem | awk '{print $3/$2 * 100.0}')
disk_usage=$(df -h / | awk 'NR==2 {print $5}' | sed 's/%//')
process_count=$(ps -e --no-headers | wc -l)

#The threshold value for cpu_usage is 80%
#The threshold value for memory_usage is 80%
#The threshold value for disk_usage is 80%
#The threshold value for process_count is 200
#If the current value exceed threshold value we send alert to console and log file

if awk "BEGIN {exit !($cpu_usage > 80)}"
then
    echo "WARNING: The cpu usage exceed threshold: "$cpu_usage""
    echo "WARNING: The cpu usage exceed threshold: "$cpu_usage"" >> "$LOG_FILE"
fi
if awk "BEGIN {exit !($memory_usage > 80)}"
then
    echo "WARNING: The memory usage exceed threshold: "$memory_usage""
    echo "WARNING: The memory usage exceed threshold: "$memory_usage"" >> "$LOG_FILE"
fi
if [ "$disk_usage" -gt 80 ]
then
    echo "WARNING: The disk usage exceed threshold: "$disk_usage""
    echo "WARNING: The disk usage exceed threshold: "$disk_usage"" >> "$LOG_FILE"
fi
if [ "$process_count" -gt 200 ]
then
    echo "WARNING: The process count exceed threshold: "$process_count""
    echo "WARNING: The process count exceed threshold: "$process_count"" >> "$LOG_FILE"
fi

# display the results in a dashboard format
echo "---------------------------------------------"
echo "         System Health Monitoring Dashboard         "
echo "---------------------------------------------"
echo "CPU Usage: "$cpu_usage"%"
echo "Memory Usage: "$memory_usage"%"
echo "Disk Usage: "$disk_usage"%"
echo "process count: "$process_count""
echo "---------------------------------------------"



