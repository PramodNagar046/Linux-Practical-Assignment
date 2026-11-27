#!/bin/bash
# log_summary.sh - count ERROR, WARNING and INFO entries and alert on many errors
# Usage: ./log_summary.sh /path/to/logfile

if [ $# -ne 1 ]; then
    echo "Usage: $0 /path/to/logfile"
    exit 1
fi

log="$1"

if [ ! -f "$log" ]; then
    echo "Error: '$log' is not a file"
    exit 1
fi

# grep -c prints 0 when nothing matches, so the || true only keeps the exit status clean
errors=$(grep -c "ERROR" "$log" || true)
warnings=$(grep -c "WARNING" "$log" || true)
infos=$(grep -c "INFO" "$log" || true)

echo "Log file: $log"
echo "ERROR:   $errors"
echo "WARNING: $warnings"
echo "INFO:    $infos"

if [ "$errors" -gt 3 ]; then
    echo "ALERT: more than 3 errors found ($errors)"
    exit 2
fi
