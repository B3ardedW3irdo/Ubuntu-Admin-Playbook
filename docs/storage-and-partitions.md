# Storage and Partitions

This walks through adding a new disk on Ubuntu: create a 1 TiB partition, format it ext4, mount it at `/sysadmin`, and make the mount survive a reboot.

The examples use `/dev/sdb`. That is only an example. Confirm the disk with `lsblk` first, and never run this against the operating system disk. Partitioning and formatting destroy existing data on the device you select.

## Steps

1. List the disks and find an unused one with at least 1 TiB of usable space:

```bash
lsblk
```

2. Open `fdisk` on the verified disk. Create a GPT table only if the disk is blank, then add a partition. Review the layout before you write:

```bash
sudo fdisk /dev/sdb
```

Inside `fdisk`:

```
g     (create a GPT table on a blank disk only)
n     (new partition)
Enter (accept the default partition number)
Enter (accept the default first sector)
+1T   (1 TiB, if the disk has enough usable space)
p     (print the partition table)
w     (write changes and exit)
```

3. Ask the kernel to reread the table and confirm `/dev/sdb1` exists:

```bash
sudo partprobe /dev/sdb
lsblk /dev/sdb
```

4. Create an ext4 filesystem. Double-check the device name before you do this:

```bash
sudo mkfs.ext4 /dev/sdb1
```

5. Create the mount point:

```bash
sudo mkdir -p /sysadmin
```

6. Mount it and confirm it appears at `/sysadmin`.

If `/sysadmin` already has files in it, mounting a new filesystem will hide them until you unmount. Use a fresh mount point, or back up and plan to migrate the data first. After a migration, reapply ownership, permissions, and ACLs as needed.

```bash
sudo mount /dev/sdb1 /sysadmin
df -h /sysadmin
```

7. Record the filesystem UUID for `/etc/fstab`:

```bash
sudo blkid /dev/sdb1
```

8. Back up `/etc/fstab` before editing. If an `/sysadmin` entry already exists, update it instead of adding a second one:

```bash
sudo nano /etc/fstab
```

Add this line, replacing `<UUID>` with the value from `blkid`:

```
UUID=<UUID> /sysadmin ext4 defaults 0 2
```

9. Validate the configuration before you reboot. Leave the mount point first so the unmount can succeed:

```bash
sudo systemctl daemon-reload
sudo findmnt --verify
cd /
sudo umount /sysadmin
sudo mount /sysadmin
findmnt --mountpoint /sysadmin
df -h /sysadmin
```

10. Reboot to confirm the filesystem comes back automatically:

```bash
sudo reboot
```

## Checks

After the reboot:

- `lsblk` shows `/dev/sdb1` mounted at `/sysadmin`.
- `df -h /sysadmin` shows the new filesystem and its free space.
- You can create and list a test file on that mount.

```bash
findmnt --mountpoint /sysadmin
sudo touch /sysadmin/testfile
ls -l /sysadmin/testfile
```

If the partition is still mounted at `/sysadmin` after reboot and the test file is there, the storage configuration is good.
