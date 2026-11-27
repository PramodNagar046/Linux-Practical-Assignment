# Incident 3: High CPU and memory

Screenshots for this incident are in `../Screenshots/incidents/`, in files that start with `incident-3`.

## Symptoms

The application server is slow, and monitoring reports CPU at 95% and memory at 90%.

To have something real to look at, I started a harmless busy process in the lab. `yes > /dev/null` keeps one CPU core fully busy and uses almost no memory. I started it in the background and kept its PID in a variable.

```bash
yes > /dev/null &
PID=$!
echo $PID
```

Screenshot: the busy process started and its PID

## Investigation

Step 1: inspect CPU, memory and system load.

```bash
uptime
cat /proc/loadavg
nproc
free -h
vmstat 1 5
top -b -n 1 | head -n 15
```

Screenshot: uptime, nproc and free -h

Screenshot: vmstat and the top header

The three load averages in uptime cover the last 1, 5 and 15 minutes. I compare them with the number of CPU cores from nproc, because a load of 2 is heavy on one core and normal on four. In free -h the available column matters more than free, since Linux uses spare memory for cache. In vmstat, steady non-zero values in the si and so columns mean the system is swapping, which is a strong sign of memory pressure.

Step 2: find the processes using the most CPU and memory.

```bash
ps -eo pid,user,%cpu,%mem,etime,comm --sort=-%cpu | head -n 6
ps -eo pid,user,%cpu,%mem,rss,comm --sort=-%mem | head -n 6
```

Screenshot: both ps listings

Step 3: inspect one process by its PID.

```bash
PID=$(pgrep -x yes | head -n 1)
ps -p $PID -o pid,ppid,user,%cpu,%mem,etime,stat,cmd
ls -l /proc/$PID/exe /proc/$PID/cwd
head -n 10 /proc/$PID/status
top -p $PID -b -n 1
```

Screenshot: the PID inspection commands

## Findings

In the lab the top CPU consumer is the yes process, using close to 100% of one core, while its memory use is close to zero. That matches a CPU problem with no memory problem behind it. For the 90% memory part of the report, I would look at the %mem listing and the available column in free -h, check for swapping in vmstat, and look for out-of-memory kills with `sudo journalctl -k | grep -i oom`.

## Action taken

I stopped the process with a normal kill, which sends SIGTERM and lets a program clean up after itself, then checked that it was gone.

```bash
kill $PID
ps -p $PID
pgrep -x yes
uptime
```

Screenshot: the process stopped and gone from ps

## Verification

ps -p printed no process, pgrep found nothing, and the top listing no longer shows yes. The one-minute load average then falls gradually, so uptime a minute or two later is the final check.

## Difference between kill and kill -9

kill sends SIGTERM (signal 15) by default. The process can catch it, close files, flush data, remove lock files and stop its child processes. kill -9 sends SIGKILL, which the process cannot catch or ignore, so the kernel ends it immediately with no cleanup. I use kill first, wait a few seconds, and only use kill -9 when the process is stuck and ignoring SIGTERM. I avoid force termination on databases, anything writing to disk and anything holding locks, because it can leave corrupted data, stale lock files and orphaned child processes. A process in uninterruptible sleep (state D) will not die even from kill -9 until its I/O finishes.
