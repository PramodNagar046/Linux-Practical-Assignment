#!/bin/bash
# file_check.sh - report whether a file exists and whether it is readable and writable
# Usage: ./file_check.sh /path/to/file

if [ $# -ne 1 ]; then
    echo "Usage: $0 /path/to/file"
    exit 1
fi

file="$1"

if [ ! -e "$file" ]; then
    echo "$file does not exist"
    exit 1
fi

echo "$file exists"

if [ -r "$file" ]; then
    echo "  readable: yes"
else
    echo "  readable: no"
fi

if [ -w "$file" ]; then
    echo "  writable: yes"
else
    echo "  writable: no"
fi
