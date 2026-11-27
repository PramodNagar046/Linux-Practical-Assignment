#!/bin/bash
# awk_cut_tasks.sh - Part 2B: tasks on employees.txt (comma-separated, no header)
# Columns: ID, name, department, salary, city
# Usage: run from the folder that holds employees.txt:  ./awk_cut_tasks.sh
# Output is shown on screen and saved to output/awk_cut_tasks.txt

mkdir -p output
{
    echo "--- Names and departments"
    cut -d, -f2,3 employees.txt
    echo
    echo "--- DevOps employees"
    grep "DevOps" employees.txt
    echo
    echo "--- Salary greater than 40000"
    awk -F, '$4 > 40000' employees.txt
    echo
    echo "--- Employees in Bangalore"
    grep "Bangalore" employees.txt
    echo
    echo "--- Employees per department"
    cut -d, -f3 employees.txt | sort | uniq -c
    echo
    echo "--- Highest salary"
    sort -t, -k4 -nr employees.txt | head -n 1
    echo
    echo "--- Sorted by salary, lowest first"
    sort -t, -k4 -n employees.txt
    echo
    echo "--- Total number of employees"
    wc -l < employees.txt
} | tee output/awk_cut_tasks.txt
