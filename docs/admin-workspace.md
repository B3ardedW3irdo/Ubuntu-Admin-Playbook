# Admin Workspace

I keep a dedicated `/sysadmin` directory on Ubuntu boxes so logs, scripts, and backups are not scattered around a home folder. This is the first thing I set up on a new system.

`/sysadmin` sits at the root of the filesystem, so creating it requires administrative privileges.

## Steps

1. Open a terminal and confirm which account you are using:

```bash
whoami
```

2. Create the workspace:

```bash
sudo mkdir /sysadmin
```

Enter your password if prompted.

3. Create the three subdirectories:

```bash
sudo mkdir /sysadmin/logs
sudo mkdir /sysadmin/scripts
sudo mkdir /sysadmin/backups
```

4. Confirm the directories are there and that each entry is actually a directory (the first letter of the `ls -l` output should be `d`):

```bash
ls /sysadmin
ls -l /sysadmin
```

You should see `backups`, `logs`, and `scripts`.

## Checks

```bash
ls -l /sysadmin
ls -ld /sysadmin/logs
ls -ld /sysadmin/scripts
ls -ld /sysadmin/backups
```

If those commands print information about each directory and do not report "No such file or directory," the workspace is in place. Later guides tighten ownership and permissions on this directory and use it as a backup or mount point.
