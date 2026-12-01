# Process Management

When a system feels slow or a process is stuck, I start by looking at CPU and memory use, then change priority or stop the process if I have to.

The PID `1234` in the examples is a placeholder. Always look up the real PID on your system, and do not renice or kill critical system processes.

## Steps

1. See what is running. In `top`, press Shift+P to sort by CPU or Shift+M to sort by memory, then `q` to quit. `ps aux` gives you a snapshot and the PID you need:

```bash
top
ps aux
```

2. Confirm the process and its current nice value, then lower its CPU priority by setting nice to 10. Check the value again afterward:

```bash
ps -p 1234 -o pid,ni,comm
sudo renice 10 -p 1234
ps -p 1234 -o pid,ni,comm
```

3. To stop a process, confirm the PID first, then send SIGTERM (15) and give it a chance to exit cleanly. Use SIGKILL (9) only if it is still running, you are sure you have the right process, and it has to go:

```bash
ps -p 1234 -o pid,comm
kill -15 1234
ps -p 1234
ps -p 1234 -o pid,comm
kill -9 1234   # only if it is still running and the identity matches
```

4. For a wider view of the machine, use `top` again, then check memory and swap with `free -h`. `vmstat 2 5` prints one line of averages since boot, then four more samples two seconds apart:

```bash
top
free -h
vmstat 2 5
```

## Checks

- `top` or `ps aux` shows running processes and their CPU and memory use.
- The new nice value appears in the `NI` column of `ps -p 1234 -o pid,ni,comm`.
- A terminated process no longer appears in `ps -p 1234`.
- `free -h` reports memory and swap, and `vmstat 2 5` prints resource statistics.
