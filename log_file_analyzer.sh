
#!/bin/bash

################################################################################
# Project : Web Server Log Analyzer
# Author  : @sairam
# Date    : 28-12-2026
# Version : v2
#
# Description:
# Analyzes Nginx/Apache access logs and generates a summarized report.
#
# Features:
# 1. Total HTTP requests
# 2. Count 404, 403 and 500 errors
# 3. Top 10 requested pages
# 4. Top 10 requesting IP addresses
# 5. Failed request percentage
# 6. IP addresses generating more than 100 requests
# 7. Save report to report.txt
#
# Usage:
# ./analyze_logs.sh /path/to/access.log
################################################################################

set -euo pipefail

# Script configuration
readonly SCRIPT_NAME="web_log_analyzer"
readonly REPORT_FILE="report.txt"
readonly IP_THRESHOLD=100

# Error handling function
die() {
    echo "$SCRIPT_NAME: $*" >&2
    exit 1
}

# Validate arguments
[[ $# -eq 1 ]] || die "Usage: ./analyze_logs.sh /path/to/access.log"

LOG_FILE="$1"

# Validate log file
[[ -f "$LOG_FILE" ]] || die "Error: Log file does not exist."
[[ -r "$LOG_FILE" ]] || die "Error: Log file is not readable."

# Create report
{
    echo "======================================================"
    echo "              WEB SERVER LOG ANALYZER"
    echo "======================================================"

    echo "Log File      : $LOG_FILE"
    echo "Analysis Date : $(date)"
    echo

    # Total requests
    total_requests=$(awk 'END {print NR}' "$LOG_FILE")

    # HTTP status code counts
    error_404=$(awk '$9 == 404 {count++} END {print count+0}' "$LOG_FILE")
    error_403=$(awk '$9 == 403 {count++} END {print count+0}' "$LOG_FILE")
    error_500=$(awk '$9 == 500 {count++} END {print count+0}' "$LOG_FILE")

    # Failed requests: HTTP 4xx and 5xx
    failed_requests=$(awk '$9 ~ /^[45][0-9][0-9]$/ {count++} END {print count+0}' "$LOG_FILE")

    # Calculate failure percentage
    failure_percentage=$(awk -v failed="$failed_requests" -v total="$total_requests" \
        'BEGIN {
            if (total > 0)
                printf "%.2f", (failed/total)*100
            else
                print "0.00"
        }')

    echo "---------------- REQUEST SUMMARY ----------------"
    echo "Total Requests          : $total_requests"
    echo "404 Not Found Errors    : $error_404"
    echo "403 Forbidden Errors    : $error_403"
    echo "500 Server Errors       : $error_500"
    echo "Total Failed Requests   : $failed_requests"
    echo "Failure Percentage      : $failure_percentage%"
    echo

    # Top 10 requested pages
    echo "---------------- TOP 10 REQUESTED PAGES ----------------"

    awk '
    {
        if (match($0, /"[^"]+"/)) {
            request = substr($0, RSTART+1, RLENGTH-2)
            split(request, fields, " ")

            if (fields[2] != "")
                print fields[2]
        }
    }' "$LOG_FILE" |
    sort |
    uniq -c |
    sort -rn |
    head -10

    echo

    # Top 10 requesting IP addresses
    echo "---------------- TOP 10 REQUESTING IPs ----------------"

    awk '{print $1}' "$LOG_FILE" |
    sort |
    uniq -c |
    sort -rn |
    head -10

    echo

    # IP addresses exceeding the request threshold
    echo "---------------- HIGH REQUEST IP ADDRESSES ----------------"
    echo "IP addresses with more than $IP_THRESHOLD requests:"

    awk '{print $1}' "$LOG_FILE" |
    sort |
    uniq -c |
    awk -v threshold="$IP_THRESHOLD" '$1 > threshold {print "Requests: " $1, "IP: " $2}'

    echo

    # Report completion
    echo "======================================================"
    echo "                 REPORT COMPLETED"
    echo "======================================================"

} | tee "$REPORT_FILE"

echo
echo "Report saved to: $REPORT_FILE"
