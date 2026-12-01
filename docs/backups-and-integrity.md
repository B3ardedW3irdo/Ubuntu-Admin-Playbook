# Backups and Integrity Checks

This is how I take a compressed backup of `/sysadmin`, confirm it has not been changed, restore it somewhere safe, and compare the restored files with the originals. The same idea, SHA-256 plus `tar`, is what the scripts in this repo use for a home `Documents` folder.

Run the `tar` and checksum commands from a directory outside `/sysadmin` that you can write to. Use `sudo` for archive creation and `diff` if your account cannot read everything under `/sysadmin`.

## Steps

1. Create a gzip-compressed archive:

```bash
tar -czvf sysadmin_backup.tar.gz /sysadmin
```

`-c` creates the archive, `-z` compresses it, `-v` lists the files as they are added, and `-f` names the file.

2. Confirm the archive exists and list its contents without extracting it:

```bash
ls -lh sysadmin_backup.tar.gz
tar -tzf sysadmin_backup.tar.gz
```

3. Write a SHA-256 checksum before you restore anything. You can use this later to tell whether the archive was modified or corrupted:

```bash
sha256sum sysadmin_backup.tar.gz > sysadmin_backup.sha256
```

4. Make a temporary restore directory so you do not overwrite the live files:

```bash
mkdir -p /tmp/sysadmin_restore
```

5. Check the checksum first, and only extract after it reports `OK`:

```bash
sha256sum -c sysadmin_backup.sha256
tar -xzvf sysadmin_backup.tar.gz -C /tmp/sysadmin_restore
```

The restored files should land under `/tmp/sysadmin_restore/sysadmin`.

6. You can run the integrity check again after the extract if you want to be thorough:

```bash
sha256sum -c sysadmin_backup.sha256
```

A good result looks like: `sysadmin_backup.tar.gz: OK`.

7. Compare the restored copy with the original. No output from `diff` means the contents match:

```bash
diff -r /sysadmin /tmp/sysadmin_restore/sysadmin
```

## Checks

- `ls -lh` shows `sysadmin_backup.tar.gz`.
- `tar -tzf` lists the files in the archive.
- `sha256sum -c` reports `sysadmin_backup.tar.gz: OK`.
- The restored files are under `/tmp/sysadmin_restore/sysadmin`.
- `diff -r` reports no differences.

For a scheduled backup of your `Documents` folder, see [Services, Cron, and Printing](services-cron-and-printing.md) and the scripts under `scripts/`.
