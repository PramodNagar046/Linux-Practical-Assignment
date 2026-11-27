#!/bin/bash
# grep_tasks.sh - Part 2A: search tasks on server.log (plus head and tail)
# Usage: run from the folder that holds server.log:  ./grep_tasks.sh
# Output is shown on screen and saved to output/grep_tasks.txt

mkdir -p output
{
    echo "--- All ERROR lines"
    grep "ERROR" server.log
    echo
    echo "--- Number of ERROR lines"
    grep -c "ERROR" server.log
    echo
    echo "--- All WARNING lines"
    grep "WARNING" server.log
    echo
    echo "--- Lines containing Database"
    grep "Database" server.log
    echo
    echo "--- First five lines"
    head -n 5 server.log
    echo
    echo "--- Last three lines"
    tail -n 3 server.log
    echo
    echo "--- Search for error regardless of case"
    grep -i "error" server.log
} | tee output/grep_tasks.txt
