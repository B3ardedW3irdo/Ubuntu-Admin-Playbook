# Ubuntu Admin Playbook

These are the Ubuntu procedures I keep around for routine system administration. They start with a simple `/sysadmin` workspace and go through users, permissions, backups, storage, SSH, and troubleshooting.

I wrote this for Ubuntu with a sudo-capable account. A few of the guides (partitioning, RAID, static IP, GRUB, and fstab edits) can take a system down if you point them at the wrong disk, interface, or config file. Read those all the way through and confirm the device names on your machine before you run anything.

## What's in here

The guides live in `docs/` and are meant to be followed in this order, since later ones build on earlier work:

1. [Admin workspace](docs/admin-workspace.md)
2. [File management](docs/file-management.md)
3. [Users, groups, and sudo](docs/users-and-sudo.md)
4. [Permissions and ACLs](docs/permissions-and-acls.md)
5. [Backups and integrity checks](docs/backups-and-integrity.md)
6. [Package management](docs/package-management.md)
7. [Storage and partitions](docs/storage-and-partitions.md)
8. [RAID 1 mirrored storage](docs/raid1-mirrored-storage.md)
9. [Process management](docs/process-management.md)
10. [Kernel and boot](docs/kernel-and-boot.md)
11. [Services, cron, and printing](docs/services-cron-and-printing.md)
12. [Networking and SSH](docs/networking-and-ssh.md)
13. [Logging and troubleshooting](docs/logging-and-troubleshooting.md)

`scripts/` has two helper programs for home-directory backups:

- `backup-documents.sh` builds a timestamped `.tar.gz` of a folder (by default `$HOME/Documents`) and writes a SHA-256 checksum next to it.
- `verify-backup.sh` checks that checksum and lists the archive contents.

## Using the guides

Each document is a stand-alone walk-through with the commands I actually run and a short list of checks at the end. Names like `sysuser`, `enp0s3`, `/dev/sdb`, and `192.168.1.100` are examples. Swap in the values from your system.

You do not need extra disks for most of the playbook. The storage and RAID guides do, and they will wipe the disks you pass to `fdisk`, `mdadm`, or `mkfs`.

## Backup scripts

Copy the scripts somewhere on your PATH, such as `~/bin`, and make sure they are executable:

```bash
mkdir -p "$HOME/bin" "$HOME/backups"
cp scripts/backup-documents.sh scripts/verify-backup.sh "$HOME/bin/"
chmod 700 "$HOME/bin/backup-documents.sh" "$HOME/bin/verify-backup.sh"
```

Run a backup, then verify the newest archive:

```bash
backup-documents.sh
verify-backup.sh
```

You can also pass a source and destination, or point the verifier at a specific file:

```bash
backup-documents.sh "$HOME/Documents" "$HOME/backups"
verify-backup.sh --latest
verify-backup.sh "$HOME/backups/documents-2026-12-01-020000.tar.gz"
```

The backup directory has to sit outside the folder you are archiving, so old backups are not pulled into the next one. Archives and checksum files are created with mode `600`.

To run it every day at 2:00 a.m., add a cron line that uses the full path to the script:

```
0 2 * * * /home/YOUR_USERNAME/bin/backup-documents.sh >> /home/YOUR_USERNAME/backups/backup.log 2>&1
```

There is a longer walk-through, including a CUPS test printer, in [Services, cron, and printing](docs/services-cron-and-printing.md). The general `/sysadmin` backup and restore process is in [Backups and integrity checks](docs/backups-and-integrity.md).

## License

MIT License. Copyright (c) 2026 B3ardedW3irdo.
