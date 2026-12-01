# Users, Groups, and sudo

This is how I add a regular account, put it in an administrative group, and give that group sudo access.

The examples use a user named `sysuser` and a group named `sysadmin`. Change those names if you already use them for something else.

## Steps

1. Create the account and set a password. The `-m` option creates the home directory:

```bash
sudo useradd -m sysuser
sudo passwd sysuser
```

2. Create the administrative group:

```bash
sudo groupadd sysadmin
```

3. Add the user to the group without dropping any groups they already have:

```bash
sudo usermod -aG sysadmin sysuser
```

4. Give the group sudo rights. Always edit the sudoers file with `visudo` so a typo does not lock you out of privilege escalation:

```bash
sudo visudo
```

Add this line:

```
%sysadmin ALL=(ALL) ALL
```

5. Confirm the account exists and that `sysuser` is in the `sysadmin` group:

```bash
getent passwd sysuser
getent group sysadmin
groups sysuser
```

6. Switch to the new account and test sudo. `sudo -l` lists what the account is allowed to run. `sudo whoami` should print `root` if access is working.

```bash
su - sysuser
sudo -l
sudo whoami
```

Type `exit` when you are done to return to your original account.

## Checks

Run these as `sysuser` for the sudo tests:

```bash
getent passwd sysuser
getent group sysadmin
groups sysuser
sudo -l
sudo whoami
```

You want the user and group present, `sysuser` listed as a member of `sysadmin`, sudo privileges visible in `sudo -l`, and `sudo whoami` returning `root`.
