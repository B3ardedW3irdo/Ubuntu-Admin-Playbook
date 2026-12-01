# RAID 1 Mirrored Storage

This sets up a two-disk RAID 1 array on Ubuntu, formats it ext4, mounts it at `/mnt/raid1`, and keeps both the array and the mount across reboots. RAID 1 gives you disk redundancy. It is not a substitute for backups.

The examples use blank, unused whole disks `/dev/sdb` and `/dev/sdc`. Confirm the names, sizes, and mount status on your machine and substitute those names everywhere. Equal-size disks are best; usable capacity follows the smaller disk.

Creating the array and formatting it will destroy data on the disks you select. Back up anything you need first. Do not use the operating system disk, a mounted disk, or a disk that already belongs to another array. Confirm `/dev/md0` is unused, and stop if you see unexpected signatures or partitions.

## Steps

1. Install `mdadm`:

```bash
sudo apt update
sudo apt install mdadm
```

2. Identify the two disks:

```bash
lsblk -o NAME,SIZE,MODEL,SERIAL,FSTYPE,MOUNTPOINTS
sudo fdisk -l /dev/sdb /dev/sdc
```

3. Create the mirror. Run this as one command, and continue only when you are sure the disks are the right ones:

```bash
sudo mdadm --create /dev/md0 --level=1 --raid-devices=2 /dev/sdb /dev/sdc
```

4. Wait for the initial synchronization to finish before you go on. Recheck until `/proc/mdstat` shows `[UU]` with no recovery or resync in progress, and `mdadm` reports two active devices and zero failed devices:

```bash
cat /proc/mdstat
sudo mdadm --detail /dev/md0
```

5. Format the array, not the individual member disks:

```bash
sudo mkfs.ext4 /dev/md0
```

6. Mount it on an empty directory and confirm the source is the RAID device and the type is ext4:

```bash
sudo mkdir -p /mnt/raid1
sudo mount /dev/md0 /mnt/raid1
findmnt /mnt/raid1
df -h /mnt/raid1
```

7. Save the array definition so it assembles after reboot. Back up the config first. Copy the `ARRAY` line for this array, including its RAID UUID, into the file. Keep exactly one definition for that UUID; update a matching line instead of appending a duplicate, and leave other arrays alone:

```bash
sudo cp /etc/mdadm/mdadm.conf /etc/mdadm/mdadm.conf.bak
sudo mdadm --detail --scan
sudo nano /etc/mdadm/mdadm.conf
```

Then regenerate the initramfs for the installed kernels and fix any errors before you reboot:

```bash
sudo update-initramfs -u -k all
```

8. Record the ext4 filesystem UUID (this is not the same as the RAID UUID in `mdadm.conf`), then back up and edit `/etc/fstab`:

```bash
sudo blkid /dev/md0
sudo cp /etc/fstab /etc/fstab.bak
sudo nano /etc/fstab
```

Add this single entry, replacing `<UUID>` with the filesystem UUID. Update an existing entry for this filesystem or mount point rather than creating a duplicate:

```
UUID=<UUID> /mnt/raid1 ext4 defaults 0 2
```

9. Test the mount from `fstab` before you reboot. Leave the mount directory and stop anything using it, then remount and confirm ext4 is at `/mnt/raid1`. Resolve errors here, not after a restart:

```bash
sudo systemctl daemon-reload
sudo findmnt --verify --verbose
cd /
sudo umount /mnt/raid1
sudo mount -a
findmnt /mnt/raid1
```

10. Write a test file, leave it there through the reboot, and restart during a maintenance window:

```bash
echo "RAID 1 test" | sudo tee /mnt/raid1/raid-test.txt
cat /mnt/raid1/raid-test.txt
sudo reboot
```

## Checks

After you sign back in:

```bash
cat /proc/mdstat
sudo mdadm --detail /dev/md0
lsblk -f
findmnt /mnt/raid1
df -h /mnt/raid1
cat /mnt/raid1/raid-test.txt
```

- The array should be active RAID 1. `[UU]` means both members are up. `mdadm` should show two active devices and zero failed devices after sync.
- The ext4 filesystem should mount at `/mnt/raid1` on its own, with the expected filesystem UUID and free space.
- The test file should still contain `RAID 1 test`. Remove it when you are done:

```bash
sudo rm /mnt/raid1/raid-test.txt
```

If the array comes back under a different `/dev/md` name, identify it by RAID UUID with `mdadm --detail --scan` and use the actual device path for inspection. The `fstab` mount stays tied to the filesystem UUID. The setup is complete when both mirrors are healthy, the filesystem mounts automatically, and you can read and write files on it.
