#!/bin/bash
# part1_commands.sh - Part 1: Basic Linux commands
# Builds the /opt/company directory structure and shows files, permissions and ownership.
# Run it on a fresh start. If /opt/company already exists, remove it first with:
#   sudo rm -rf /opt/company

BASE=/opt/company
ME=$(id -un)

if [ -d "$BASE/logs" ]; then
    echo "$BASE already exists. Remove it first (sudo rm -rf $BASE) and run again."
    exit 1
fi

echo "== 1-2. Create /opt/company and its four directories"
sudo mkdir -p "$BASE"
sudo chown -R "$ME":"$ME" "$BASE"      # so my own user can create files inside
cd "$BASE" || exit 1
mkdir logs backup scripts config
ls -l "$BASE"

echo "== 3. Create five sample .log files in logs"
touch logs/application.log logs/system.log logs/access.log logs/error.log logs/debug.log
ls -l logs

echo "== 4. Copy application.log to backup, then rename the original"
cp logs/application.log backup/
mv logs/application.log logs/app-2026.log
ls -l logs backup

echo "== 5. Move one file (debug.log) from logs to backup"
mv logs/debug.log backup/
ls -l logs backup

echo "== 6. Find all .log files under the company directory"
find "$BASE" -name "*.log"

echo "== 7. Permissions, ownership and working directory"
pwd
ls -l logs backup
ls -ld "$BASE" "$BASE"/*
stat logs/app-2026.log

echo "== 7b. Change permissions and ownership, then show the result"
chmod 750 scripts config
chmod 640 logs/app-2026.log
sudo chown -R "$ME":"$ME" "$BASE"
ls -ld scripts config
ls -l logs

echo "== 8. Save a directory listing to directory_listing.txt"
ls -lR "$BASE" > "$BASE"/directory_listing.txt
cat "$BASE"/directory_listing.txt

echo "== Directory tree"
if command -v tree > /dev/null; then
    tree "$BASE"
else
    find "$BASE" | sort
fi
