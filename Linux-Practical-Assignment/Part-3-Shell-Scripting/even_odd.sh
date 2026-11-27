#!/bin/bash
# even_odd.sh - print whether a number is even or odd
# Usage: ./even_odd.sh [number]

if [ -n "$1" ]; then
    num="$1"
else
    read -p "Enter a number: " num
fi

# Accept whole numbers only, with an optional minus sign
if ! [[ "$num" =~ ^-?[0-9]+$ ]]; then
    echo "Error: '$num' is not a whole number"
    exit 1
fi

if [ $((num % 2)) -eq 0 ]; then
    echo "$num is even"
else
    echo "$num is odd"
fi
