#!/bin/bash
# directory_backup.sh - create a timestamped .tar.gz backup of a directory
# Usage: ./directory_backup.sh /path/to/directory [backup_folder]
# Backups go to ~/backups unless a second argument is given.

if [ $# -lt 1 ]; then
    echo "Usage: $0 /path/to/directory [backup_folder]"
    exit 1
fi

source_dir="${1%/}"
backup_dir="${2:-$HOME/backups}"

if [ ! -d "$source_dir" ]; then
    echo "Error: '$source_dir' is not a directory"
    exit 1
fi

if [ ! -r "$source_dir" ]; then
    echo "Error: no read permission on '$source_dir'"
    exit 1
fi

mkdir -p "$backup_dir" || { echo "Error: cannot create '$backup_dir'"; exit 1; }

timestamp=$(date +%Y%m%d_%H%M%S)
archive="$backup_dir/$(basename "$source_dir")_$timestamp.tar.gz"

# -C moves into the parent folder so the archive does not store the full absolute path
if tar -czf "$archive" -C "$(dirname "$source_dir")" "$(basename "$source_dir")"; then
    echo "Backup successful: $archive"
    ls -lh "$archive"
else
    echo "Backup failed"
    exit 1
fi
