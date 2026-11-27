# Linux Practical Assignment

Name: Pramod Nagar
Batch: NOV26
Trainer: Sarika

## About this assignment

A 100-mark practical covering basic Linux commands, text processing and log analysis, shell scripting, four incident scenarios, and a server health monitoring script. The work was done on a lab server with the supplied sample files, and nothing was run on a production system.

## Environment

Ubuntu Server on an AWS EC2 instance, reached over SSH from a Mac. The exact version is shown by `lsb_release -a`, in the Part 1 screenshots.

## Repository layout

| Folder | Contents |
| --- | --- |
| Part-1-Basic-Linux | commands.txt, part1_commands.sh, directory_listing.txt |
| Part-2-Text-Processing | grep_tasks.sh, sed_tasks.sh, awk_cut_tasks.sh, and an output folder with the results |
| Part-3-Shell-Scripting | six scripts: even_odd, file_check, disk_alert, resource_summary, directory_backup, log_summary |
| Part-4-Incident-Scenarios | one report per incident, each with symptoms, investigation, findings, action and verification |
| Part-5-Health-Monitoring | server_health.sh, server_report.txt, crontab.txt |
| Screenshots | terminal screenshots, one folder per part |

## How to run the scripts

Make them executable first with `chmod +x *.sh`.

- Part 2: copy the sample files (server.log, application.log, employees.txt) into one folder, `cd` into it and run `./grep_tasks.sh`, `./sed_tasks.sh` and `./awk_cut_tasks.sh`. Each writes its results to an `output` folder and never changes the original files.
- Part 3: `./even_odd.sh 7`, `./file_check.sh /path/to/file`, `./disk_alert.sh [threshold]`, `./resource_summary.sh`, `./directory_backup.sh /path/to/directory [backup_folder]` and `./log_summary.sh /path/to/logfile`.
- Part 5: `./server_health.sh <process_name> [disk_threshold]`, for example `./server_health.sh sshd`. It saves its report to server_report.txt next to the script.

## Completed tasks

- Part 1: directory structure, file operations, permissions and a directory listing
- Part 2: server.log and employees.txt tasks, with output files
- Part 3: six shell scripts with input checks and exit statuses
- Part 4: four incident reports
- Part 5: server_health.sh and its report, plus the bonus cron entry in crontab.txt

Tasks I could not complete: none.
