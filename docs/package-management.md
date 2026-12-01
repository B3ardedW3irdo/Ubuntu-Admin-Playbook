# Package Management

These are the APT commands I use on Ubuntu to install a package, confirm it is there, apply updates, and remove something I no longer need. The walk-through uses `htop` as a sample package.

## Steps

1. Refresh the local package index so the system knows what versions are available:

```bash
sudo apt update
```

2. Install `htop` and accept the prompt automatically:

```bash
sudo apt install -y htop
```

APT also pulls in any required dependencies.

3. Confirm the command is on your PATH and print its version:

```bash
command -v htop
htop --version
```

A path such as `/usr/bin/htop` and a version number mean the package is installed.

4. Update the packages already on the system:

```bash
sudo apt update
sudo apt upgrade -y
```

`apt update` only refreshes package information. `apt upgrade` installs the available updates.

5. Remove `htop` when you are done with it:

```bash
sudo apt remove -y htop
```

6. Confirm it is gone:

```bash
command -v htop
```

No output means `htop` is no longer on your PATH. Running `htop` after removal should produce a command-not-found message.

## Checks

- `apt update` finishes without repository errors.
- `command -v htop` returns a path after installation.
- `htop --version` prints the installed version.
- `apt upgrade` completes and reports the package status.
- `command -v htop` produces no output after removal.
