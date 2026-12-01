# Kernel and Boot

This covers checking the running kernel, loading or unloading a module, and giving the GRUB menu a little more time on the screen.

## Steps

1. Print the kernel release, and use `uname -a` if you want the broader system string:

```bash
uname -r
uname -a
```

2. List loaded modules, then inspect the `loop` module before changing anything. `loop` supports loopback block devices:

```bash
lsmod
modinfo loop
```

3. Load the module and confirm it appears in the list:

```bash
sudo modprobe loop
lsmod | grep "^loop "
```

4. Before unloading it, check for attached loop devices with `losetup -l`. Then try to remove the module, but only if nothing is using it. Do not force the removal. If the module is built into the kernel or still in use, it may not unload:

```bash
sudo modprobe -r loop
lsmod | grep "^loop "
```

5. Edit the GRUB timeout. On many Ubuntu systems the default is 5 seconds. I change it to 10 so there is more time to use the boot menu:

```bash
sudo nano /etc/default/grub
```

Find `GRUB_TIMEOUT=5` and change that line to `GRUB_TIMEOUT=10`. Save with Ctrl+O, press Enter, and leave the editor with Ctrl+X.

6. Write the new configuration and confirm the saved value:

```bash
sudo update-grub
grep "^GRUB_TIMEOUT=" /etc/default/grub
```

`update-grub` should finish without errors, and the grep should show `GRUB_TIMEOUT=10`.

7. Save your work and reboot:

```bash
sudo reboot
```

Watch for the GRUB menu during startup. It should wait 10 seconds when the menu is shown. Sign back in after Ubuntu starts.

## Checks

- `uname -r` still reports a kernel release after the restart.
- `lsmod | grep "^loop "` tells you whether `loop` stayed unloaded. The system may load it again on its own if something needs it.
- `grep "^GRUB_TIMEOUT=" /etc/default/grub` returns `GRUB_TIMEOUT=10`.
- `sudo update-grub` completed successfully, and the GRUB menu used the new timeout when it was visible.
- Ubuntu reaches the login screen or a terminal, and you can sign in.
