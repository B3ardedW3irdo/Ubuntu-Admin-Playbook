# Permissions and ACLs

Once `/sysadmin` exists, I lock it down so only the administrator group and a named user can use it. This uses regular mode bits, special permissions (SGID, the sticky bit, and SUID), and ACLs, with least privilege in mind.

Create the `sysuser` account and `sysadmin` group first (see [Users, Groups, and sudo](users-and-sudo.md)). If `setfacl` is missing, install the `acl` package.

## Steps

1. Create the directory if it is not already there:

```bash
sudo mkdir -p /sysadmin
```

2. Make `root` the owner and `sysadmin` the group:

```bash
sudo chown root:sysadmin /sysadmin
```

3. Give the owner and group read, write, and execute access, and give everyone else nothing. Mode `770` is `rwx` for owner, `rwx` for group, and no permissions for others:

```bash
sudo chmod 770 /sysadmin
```

4. Set SGID so new files and subdirectories inherit the `sysadmin` group:

```bash
sudo chmod g+s /sysadmin
```

5. Set the sticky bit so people in the group cannot delete files they do not own:

```bash
sudo chmod +t /sysadmin
```

6. SUID belongs on an executable, not on the shared directory itself. Only apply it to an approved, root-owned native binary in an administrator-controlled directory that unprivileged users cannot write to. Skip this step if you do not have an approved executable.

```bash
sudo chmod u+s /usr/local/sbin/admin_tool
```

A SUID executable runs with the owner's privileges, so treat this carefully.

7. Grant `sysuser` access through an ACL, even if that account is not the directory's primary group:

```bash
sudo setfacl -m u:sysuser:rwx /sysadmin
```

8. Set a default ACL so new items in `/sysadmin` inherit that access:

```bash
sudo setfacl -d -m u:sysuser:rwx /sysadmin
```

## Checks

1. Look at the directory itself:

```bash
ls -ld /sysadmin
```

`root` should be the owner, `sysadmin` the group, the group execute position should show `s` for SGID, the others execute position should show the sticky-bit indicator, and a `+` should appear when an ACL is present.

2. If you applied SUID, confirm it on the executable:

```bash
ls -l /usr/local/sbin/admin_tool
```

The owner's execute position should contain `s`.

3. Inspect the ACL:

```bash
getfacl /sysadmin
```

`sysuser` should have `rwx`, and the default ACL entry should be listed.

4. Switch to the authorized user and make sure they can use the directory:

```bash
su - sysuser
cd /sysadmin
touch permission_test
ls -l permission_test
getfacl permission_test
```

A regular file can inherit read and write access without being executable. Type `exit` when finished. If `sysuser` can enter the directory, create the test file, and the file picks up the expected group and ACL, the permissions are doing what they should.
