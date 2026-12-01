# Services, Cron, and Printing

This guide covers three related tasks: managing a systemd service, scheduling a daily backup of the `Documents` folder, and setting up a virtual PDF printer with CUPS so you can test printing without a physical device.

A ready-to-use version of the backup script, with SHA-256 checksums, lives in `scripts/backup-documents.sh`. A companion script, `scripts/verify-backup.sh`, checks an archive and lists what is inside it. You can copy both into `~/bin` or run them from this repository.

## Manage cron as a service

1. Install cron, CUPS, and the CUPS-PDF driver from an account that can use sudo:

```bash
sudo apt update
sudo apt install cron cups cups-client printer-driver-cups-pdf
```

2. Check whether cron is running, then stop and start it once so you can see basic service control. Do this during a maintenance window, because stopping cron pauses scheduled jobs:

```bash
systemctl status cron
sudo systemctl stop cron
sudo systemctl start cron
```

3. Enable cron at boot and confirm it is enabled and active:

```bash
sudo systemctl enable cron
systemctl is-enabled cron
systemctl is-active cron
```

## Schedule a Documents backup

4. Create the folders you need. The backup directory sits outside `Documents` so old archives are not pulled into the next backup:

```bash
mkdir -p "$HOME/Documents" "$HOME/bin" "$HOME/backups"
```

5. Install the backup script. Either copy the one from this repo or create `~/bin/backup-documents.sh` yourself. The short version below creates a dated archive. The repo script also writes and checks a SHA-256 file:

From the root of this repository:

```bash
cp scripts/backup-documents.sh scripts/verify-backup.sh "$HOME/bin/"
```

If you are writing a minimal script by hand instead:

```bash
nano "$HOME/bin/backup-documents.sh"
```

```bash
#!/bin/bash
set -e
mkdir -p "$HOME/backups"
tar -czf "$HOME/backups/documents-$(date +%F-%H%M%S).tar.gz" -C "$HOME" Documents
```

6. Make it executable, run it once, and look at the archive before you schedule anything:

```bash
chmod 700 "$HOME/bin/backup-documents.sh"
"$HOME/bin/backup-documents.sh"
ls -lh "$HOME"/backups/documents-*.tar.gz
```

If you used the repo script, also run:

```bash
"$HOME/bin/verify-backup.sh"
```

7. Add a daily cron job at 2:00 a.m. Prefer the full path to the script in crontab. Output and errors go to `backup.log`:

```bash
crontab -e
```

```
0 2 * * * /home/YOUR_USERNAME/bin/backup-documents.sh >> /home/YOUR_USERNAME/backups/backup.log 2>&1
```

Replace `YOUR_USERNAME` with your account name.

8. Confirm the crontab entry, then inspect the newest archive. The manual run proves the script works; cron itself will run at the next 2:00 a.m.:

```bash
crontab -l
tar -tzf "$(ls -t "$HOME"/backups/documents-*.tar.gz | head -n 1)"
```

Or use the verifier:

```bash
verify-backup.sh --latest
```

## Set up a virtual PDF printer

9. Start CUPS, enable it at boot, and confirm it is active. The admin page is at http://localhost:631:

```bash
sudo systemctl enable --now cups
systemctl is-active cups
```

10. List printers and look for a queue named `PDF`. The CUPS-PDF driver usually creates it. If it is missing, open http://localhost:631, go to Administration > Add Printer, and choose the CUPS-PDF virtual printer:

```bash
lpstat -p -d
```

11. Send a short test document to that queue. The virtual printer should write a PDF, typically under `~/PDF`:

```bash
printf "Ubuntu printing test\n" > "$HOME/print-test.txt"
lp -d PDF "$HOME/print-test.txt"
```

## Checks

- `systemctl is-active cron` and `systemctl is-active cups` both return `active`.
- `systemctl is-enabled cron` returns `enabled`.
- `crontab -l` shows the 2:00 a.m. backup job.
- A compressed backup exists in `~/backups`, and `tar -tzf` or `verify-backup.sh` can read it without errors. After 2:00 a.m., confirm cron created a new archive and check `~/backups/backup.log` for errors.
- `lpstat -p -d` lists the PDF printer; `lpstat -o PDF` shows any outstanding jobs.
- A new PDF appears in `~/PDF` after the test job. If it does not, check the CUPS queue and `systemctl status cups`.
