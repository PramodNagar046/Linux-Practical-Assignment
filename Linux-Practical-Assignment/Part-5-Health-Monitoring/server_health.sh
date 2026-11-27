#!/bin/bash
# server_health.sh - basic server health report
# Usage: ./server_health.sh <process_name> [disk_threshold]
#   process_name    application process to check, for example sshd or nginx
#   disk_threshold  warn when root usage is above this percentage (default 80)
# The report is shown on screen and saved to server_report.txt next to the script.
# Exit status: 0 when everything is fine, 1 when a warning or alert was raised.

if [ $# -lt 1 ]; then
    echo "Usage: $0 <process_name> [disk_threshold]"
    exit 1
fi

proc="$1"
threshold="${2:-80}"

# Keep the report next to the script so it also works when started by cron
report="$(dirname "$(readlink -f "$0")")/server_report.txt"

{
    echo "===== Server health report ====="
    echo "Generated: $(date '+%Y-%m-%d %H:%M:%S %Z')"
    echo "Hostname:  $(hostname)"
    echo

    echo "--- Uptime ---"
    uptime -p
    echo

    echo "--- Root filesystem ---"
    df -h /
    usage=$(df --output=pcent / | tail -n 1 | tr -dc '0-9')
    echo "Usage: ${usage}%"
    if [ "$usage" -gt "$threshold" ]; then
        echo "WARNING: disk usage is above ${threshold}%"
    fi
    echo

    echo "--- Memory ---"
    free -m | awk '/^Mem:/ {print "Available: " $7 " MB of " $2 " MB total"}'
    echo

    echo "--- Top 5 processes by CPU ---"
    ps -eo pid,user,%cpu,%mem,comm --sort=-%cpu | head -n 6
    echo

    echo "--- Application check: $proc ---"
    if pids=$(pgrep -x "$proc" | paste -sd, -) && [ -n "$pids" ]; then
        echo "$proc is running (PID $pids)"
    else
        echo "ALERT: $proc is not running"
    fi
} 2>&1 | tee "$report"

# tee runs in a pipeline, so recompute the exit status from the report itself
if grep -qE "^(WARNING|ALERT):" "$report"; then
    exit 1
fi
