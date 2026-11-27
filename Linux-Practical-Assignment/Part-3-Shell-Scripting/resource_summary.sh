#!/bin/bash
# resource_summary.sh - show hostname, uptime, memory usage and the top five CPU processes

echo "Hostname: $(hostname)"
echo "Uptime:   $(uptime -p)"
echo

echo "Memory usage:"
free -h
echo

echo "Top 5 processes by CPU:"
ps -eo pid,user,%cpu,%mem,comm --sort=-%cpu | head -n 6
