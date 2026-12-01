# Networking and SSH

This is how I set a static IP on Ubuntu with Netplan, harden SSH so root cannot log in directly, and open only the ports I need in UFW.

Change the interface name, addresses, and account in the examples to match your network. `enp0s3` and `192.168.1.100` are samples, not values to copy blindly. Make network changes from a local console when you can, because a bad IP change can drop a remote session.

## Steps

1. Identify the active interface and the current Netplan file:

```bash
ip addr
ip route show
ls /etc/netplan/
```

2. Back up the existing YAML file and edit it. Replace `FILE.yaml` with the actual filename from the previous step:

```bash
sudo cp /etc/netplan/FILE.yaml /etc/netplan/FILE.yaml.bak
sudo nano /etc/netplan/FILE.yaml
```

For a sample network, the file looks like this. Keep any existing `renderer` setting, and use spaces rather than tabs for indentation:

```yaml
network:
  version: 2
  ethernets:
    enp0s3:
      dhcp4: false
      addresses: [192.168.1.100/24]
      routes:
        - to: default
          via: 192.168.1.1
      nameservers:
        addresses: [1.1.1.1, 8.8.8.8]
```

Save with Ctrl+O, press Enter, and exit with Ctrl+X.

3. Lock the file down, generate the config, and test it before it becomes permanent:

```bash
sudo chmod 600 /etc/netplan/FILE.yaml
sudo netplan generate
sudo netplan try
```

Confirm the trial only if the connection works. If it times out or you reject it, make sure the previous settings rolled back and restore the backup on disk before you try again. After a successful trial, check the address:

```bash
ip addr
```

4. Install and enable the OpenSSH server:

```bash
sudo apt update
sudo apt install openssh-server
sudo systemctl enable --now ssh
```

Before you edit the main config, look in `/etc/ssh/sshd_config.d` for an earlier `PermitRootLogin` setting. After you save, confirm the effective value is `permitrootlogin no`:

```bash
sudo nano /etc/ssh/sshd_config
```

Make sure this directive is active so root cannot log in directly:

```
PermitRootLogin no
```

Then check the syntax, print the effective setting, and restart SSH:

```bash
sudo sshd -t
sudo sshd -T | grep "^permitrootlogin "
sudo systemctl restart ssh
```

5. Install UFW if needed. Allow SSH, and any other inbound services this host needs, before you enable the firewall:

```bash
sudo apt install ufw
sudo ufw allow 22/tcp
sudo ufw enable
sudo ufw status verbose
```

Port 22/tcp should be listed as allowed.

6. From another computer on the network, connect with a normal (non-root) account that already exists on the server:

```bash
ssh adminuser@192.168.1.100
```

Replace `adminuser` and the IP address with the real account and server. Accept the host key only after you have checked its fingerprint. Once you are in, confirm the hostname and leave:

```bash
hostname
exit
```

## Checks

- `ip addr` and `ip route show` show the static address and default gateway.
- `ping -c 4 192.168.1.1` reaches the gateway. Use your own gateway address.
- `resolvectl query ubuntu.com` resolves a name.
- `sudo systemctl status ssh` shows SSH as active, and `sudo ufw status verbose` shows port 22/tcp allowed.
- A second computer can connect with SSH, run `hostname`, and exit cleanly.
