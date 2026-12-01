# Logging and Troubleshooting

When a service misbehaves, I start with the journal, narrow it to errors from the current boot, then inspect that one service. The walk-through below uses SSH as the example: it is installed and should be running, but it is inactive.

Work from a local console when you can. If you already have a working SSH session, keep it open until a second connection succeeds.

## Steps

1. Read the system journal, then press `q` to leave it:

```bash
sudo journalctl
```

2. Show error-level messages from the current boot:

```bash
sudo journalctl -p err -b
```

Look for failed services or other errors.

3. Check the SSH service and its logs, then validate the SSH configuration. Write down the service name, its status, and any error messages.

If the syntax check says `/run/sshd` is missing while SSH is stopped, create the runtime directory and run the check again:

```bash
sudo install -d -m 0755 /run/sshd
```

```bash
sudo systemctl status ssh
sudo journalctl -u ssh
sudo sshd -t
```

4. If `sudo sshd -t` reports an error, note the filename and line number. Back up that file before you edit it. The commands below use `/etc/ssh/sshd_config`. If the error points at a file under `/etc/ssh/sshd_config.d`, use that path for both the backup and the edit.

```bash
sudo cp -a /etc/ssh/sshd_config /etc/ssh/sshd_config.before-fix
sudo nano /etc/ssh/sshd_config
```

In nano, press Ctrl+_ and enter the reported line number. Compare the directive with `man sshd_config`. Fix a typo or an invalid value. For example, change `PermitRootLogn no` to `PermitRootLogin no`, or change `PermitRootLogin false` to `PermitRootLogin no`. Only apply that example when it matches the error you actually have.

```
PermitRootLogin no
```

Check included files and any `Match` blocks that might override the setting. Save with Ctrl+O and Enter, then exit with Ctrl+X. Run the syntax check again and repeat for each remaining error:

```bash
sudo sshd -t
```

Keep going until the check returns to the prompt with no error. If you cannot fix a change, restore the backup and run the check again. The backup may still contain the original mistake, so it also has to pass validation before you restart the service:

```bash
sudo cp -a /etc/ssh/sshd_config.before-fix /etc/ssh/sshd_config
sudo sshd -t
```

Use those restore commands only when you are rolling back. Once the intended configuration passes, start SSH if it is stopped. If it is already running, reload it to pick up the change:

```bash
sudo systemctl start ssh
sudo systemctl status ssh
sudo systemctl reload ssh
```

The service should show as active. On a socket-activated install, also look at `systemctl status ssh.socket` and test a new SSH connection if `ssh.service` is idle. If startup fails, read `sudo journalctl -u ssh -b -n 30` and deal with the reported cause before you try again.

5. Review the most recent SSH log lines and write down what you changed and what the result was:

```bash
sudo journalctl -u ssh -n 10
```

## Checks

- You can read the system logs.
- The problem and the steps you took are written down.
- `sudo systemctl status ssh` shows SSH as active.
- Recent SSH logs do not show new errors.

From another authorized computer, connect with an existing non-root account. Replace `adminuser` and `192.168.1.100` with the real username and server address, and check the host-key fingerprint before you accept it:

```bash
ssh adminuser@192.168.1.100
```

After you sign in, confirm the account and hostname, then close the session:

```bash
whoami
hostname
exit
```

A successful login and the expected `whoami` and `hostname` output confirm remote access. Record the file you corrected, the change, the successful syntax check, and the connection result.
