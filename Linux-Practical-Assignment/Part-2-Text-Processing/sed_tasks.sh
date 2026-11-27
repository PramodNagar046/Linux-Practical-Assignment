#!/bin/bash
# sed_tasks.sh - Part 2A: replace ERROR with CRITICAL in new files, originals untouched
# Usage: run from the folder that holds server.log and application.log:  ./sed_tasks.sh
# Output is shown on screen and saved to output/sed_tasks.txt

mkdir -p output
{
    sed 's/ERROR/CRITICAL/g' server.log > server_critical.log
    sed 's/ERROR/CRITICAL/g' application.log > application_critical.log

    echo "--- server_critical.log"
    cat server_critical.log
    echo
    echo "--- ERROR count: original vs new file"
    echo "server.log:            $(grep -c 'ERROR' server.log)"
    echo "server_critical.log:   $(grep -c 'ERROR' server_critical.log)"
    echo "CRITICAL in new file:  $(grep -c 'CRITICAL' server_critical.log)"
    echo
    echo "--- application_critical.log (used in Incident 2)"
    cat application_critical.log
} | tee output/sed_tasks.txt
