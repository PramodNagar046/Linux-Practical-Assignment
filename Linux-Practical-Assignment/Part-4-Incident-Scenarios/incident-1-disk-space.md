# Incident 1: Disk space critical

Screenshots for this incident are in `../Screenshots/incidents/`, in files that start with `incident-1`.

## Symptoms

Monitoring reports 95% disk utilisation on the production server, and users cannot upload files.

My lab disk was nowhere near 95%, so I built a small simulation inside `~/incident1`: a 600 MB file in uploads, five log files older than 30 days and one current log. I checked first that the root filesystem had more than 1 GB free.

```bash
mkdir -p ~/incident1/{logs,uploads,archive}
fallocate -l 600M ~/incident1/uploads/backup_dump.bin
for i in 1 2 3 4 5; do seq 1 2000 > ~/incident1/logs/app$i.log; touch -d "$((30+i*5)) days ago" ~/incident1/logs/app$i.log; done
seq 1 2000 > ~/incident1/logs/current.log
```

Screenshot: the setup commands

## Investigation

Step 1: check filesystem usage and find the affected mount point.

```bash
df -h
df -h /
df -i /
findmnt /
```

Screenshot: df -h and df -i output, with the Use% of / visible

Step 2: find which directories use the most space.

```bash
sudo du -xh / --max-depth=1 2>/dev/null | sort -rh | head -n 10
du -h --max-depth=1 ~/incident1 | sort -rh
```

Screenshot: the two du listings

Step 3: find files larger than 500 MB, and old log files.

```bash
find ~/incident1 -type f -size +500M -exec ls -lh {} \;
sudo find / -xdev -type f -size +500M -exec ls -lh {} \; 2>/dev/null
find ~/incident1/logs -name "*.log" -mtime +30 -exec ls -l --time-style=long-iso {} \;
```

Screenshot: the large file search and the old log search

## Findings

The root filesystem is the mount point that matches the Use% reported. Inside the simulation, uploads is the largest directory at about 600 MB, and backup_dump.bin is the only file over 500 MB. Five log files (app1.log to app5.log) are older than 30 days, and current.log is recent, so it must stay.

## Action taken

I archived the old logs before touching them, checked that the archive was readable, and only then removed the originals. The big file was my own simulated one, so I removed it. On a real server I would not delete it myself.

```bash
find ~/incident1/logs -name "*.log" -mtime +30 -print0 | tar --null -czf ~/incident1/archive/old_logs_$(date +%Y%m%d).tar.gz --files-from=-
tar -tzf ~/incident1/archive/old_logs_*.tar.gz
find ~/incident1/logs -name "*.log" -mtime +30 -delete
rm ~/incident1/uploads/backup_dump.bin
ls -lh ~/incident1/logs ~/incident1/archive
```

Screenshot: the archive being created and listed, then the cleanup

## Verification

I ran df -h / and du again and compared them with the first output. The free space on / is about 600 MB higher than before, and `~/incident1` is now a few kilobytes.

```bash
df -h /
du -sh ~/incident1
```

Screenshot: df -h / and du after the cleanup, next to the earlier result

## What I would confirm with the application owner before removing anything on a real server

- Whether the files are still needed, for example for audits, legal retention or customer disputes, and what the retention policy says.
- Whether a running process still writes to them. Deleting a log that is open does not free the space until the process is restarted, and `lsof +L1` shows files that were deleted but are still held open.
- Whether a backup or copy already exists somewhere else, and whether the archive destination has enough space of its own.
- Whether log rotation is configured. If it isn't, logrotate with compression and a retention period fixes the cause, so the disk does not fill up again.

I would never delete system files or the current log blindly. For a live log file that is too big, truncating it with `: > file` is safer than removing it, because the application keeps its open file handle.
