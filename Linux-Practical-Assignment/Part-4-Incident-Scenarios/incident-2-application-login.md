# Incident 2: Application login failure

Screenshots for this incident are in `../Screenshots/incidents/`, in files that start with `incident-2`.

## Symptoms

Users cannot log in, and the support team suspects database connectivity. The evidence is application.log, which has 12 lines between 10:00:01 and 10:11:50.

## Investigation

All commands were run in the Linux_Assignment_Sample_Files folder.

```bash
grep "ERROR" application.log
grep -c "ERROR" application.log
grep "ERROR" application.log | cut -d' ' -f1,3-
grep "ERROR" application.log | head -n 1
grep "ERROR" application.log | tail -n 1
sed 's/ERROR/CRITICAL/g' application.log > application_critical.log
grep -c "CRITICAL" application_critical.log
grep -c "ERROR" application_critical.log
../log_summary.sh application.log
echo $?
```

Screenshot: all ERROR lines and the count

Screenshot: timestamps and messages only

Screenshot: first and last error

Screenshot: application_critical.log, with both counts

Screenshot: log_summary.sh printing the alert, and the exit status

## Findings

The log has 5 ERROR lines. The first is at 10:03:20 (Invalid database credentials) and the last is at 10:10:40 (Database connection refused). In between there are a connection timeout at 10:06:50 and an exhausted connection pool at 10:08:20, plus two warnings about a connection retry and a slow response. The database connected at 10:01:10 and a login succeeded at 10:02:15, so the trouble started after the application had been working for a few minutes.

The log does not prove that the database is down. It shows that the application could not use its database connection from 10:03:20 onwards. Rejected credentials point at a configuration or password change, not an outage. A refused connection or timeout could come from a stopped database service, a wrong port, a firewall or a network fault. An exhausted pool may be a result of the retries and not the cause. I treat these as symptoms until something else confirms the root cause.

## Action taken

I created application_critical.log with ERROR replaced by CRITICAL, as a separate report, and left application.log unchanged. For the alert I reused log_summary.sh from Part 3. It counts ERROR lines and prints an alert when there are more than 3, so it fired with a count of 5 and exit status 2.

## Next investigations to find the root cause

- Check the state of the database service on the database host, for example with systemctl status, and read the database's own logs for the same minutes.
- Test connectivity from the application server to the database host and port, using nc -zv or ss, and check for firewall or security group changes.
- Find out whether credentials or application settings changed shortly before 10:03, by checking deployment and change records.
- Check the database's maximum connections against the application's pool size and see whether other applications are using up the connections.

## Verification

In a real incident I would repeat the check on fresh log lines after the fix. The ERROR count should stop rising, log_summary.sh should stop alerting on the new log, and a test login should succeed. In the lab there is no live system to repair, so the verification here is limited to the report and the alert behaving correctly.
