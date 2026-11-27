#!/bin/bash
# disk_alert.sh - warn when root filesystem usage is above a threshold
# Usage: ./disk_alert.sh [threshold]   (default threshold is 80)

threshold=${1:-80}

# Read the live usage of / as a plain number (for example 42), not a hard-coded value
usage=$(df --output=pcent / | tail -n 1 | tr -dc '0-9')

echo "Root filesystem usage: ${usage}%"

if [ "$usage" -gt "$threshold" ]; then
    echo "WARNING: disk usage is above ${threshold}%"
    exit 1
else
    echo "OK"
fi
