# Incident 4: Permission denied

Screenshots for this incident are in `../Screenshots/incidents/`, in files that start with `incident-4`.

## Symptoms

A developer cannot run a deployment script and gets Permission denied.

I recreated the problem in /opt/incident4 with a script that has no execute permission, and a test user called devuser in a group called developers. I used /opt because home directories on Ubuntu are closed to other users, which would hide the real problem behind a different one.

```bash
sudo mkdir -p /opt/incident4
sudo chown $USER:$USER /opt/incident4
cd /opt/incident4
printf '#!/bin/bash\necho "Deploying application..."\n' > deploy.sh
chmod 664 deploy.sh
sudo groupadd developers
sudo useradd -m -G developers devuser
./deploy.sh
sudo -u devuser /opt/incident4/deploy.sh
```

Screenshot: the setup, and both Permission denied errors

## Investigation

Inspect the permissions and ownership of the file, and the directories on the way to it.

```bash
ls -l deploy.sh
stat -c '%A %a %U:%G' deploy.sh
id devuser
namei -l /opt/incident4/deploy.sh
```

Screenshot: ls -l, stat, id and namei output

## Findings

The file is -rw-rw-r--. Nobody has the execute bit, so the shell refuses to run it, whoever tries. It belongs to my user and my group, not to developers, so even if I added the bit for the group, devuser would be outside it. The directories on the path all have the x bit, so the problem is the file.

How rwxr-xr-x reads: it is three groups of three characters. The owner has rwx (read, write and execute), the group has r-x (read and execute but no write), and others have r-x as well. In octal that is 755. For a directory the x bit means permission to enter it.

## Action taken

I gave execute permission to the owner and the developers group only, and nothing to others. I did not use chmod 777 or o+w, because a world-writable deployment script lets any user on the server change what gets deployed.

```bash
sudo chgrp developers deploy.sh
chmod 750 deploy.sh
ls -l deploy.sh
```

Screenshot: the permission change and the new listing

## Verification

devuser runs the script successfully now, while a user outside the group is still refused.

```bash
sudo -u devuser /opt/incident4/deploy.sh
sudo -u nobody /opt/incident4/deploy.sh
ls -l deploy.sh
```

Screenshot: devuser succeeding and the other user being denied

## Difference between chmod and chown

chmod changes what the owner, the group and others are allowed to do with a file (read, write, execute). chown changes who the owner is, and can change the group too. Permissions say what may be done, and ownership says who the rules apply to. Changing a file's group, as I did with chgrp, is what made the group permissions apply to devuser.

## If execution still failed

- The execute bit on every directory in the path, with namei -l, because a missing x on one directory blocks the whole route.
- Whether the user is really in the group with id. A new group membership only applies to new login sessions.
- Whether the filesystem is mounted with noexec, which stops scripts from running even with the bit set. mount | grep noexec shows it.
- The first line of the script. A wrong interpreter path or Windows line endings (CRLF) gives a bad interpreter error, which looks similar but is a different problem.
- Access control lists with getfacl, and security modules such as AppArmor or SELinux, which can block a file even when the normal permissions look right.
