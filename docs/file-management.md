# File Management

Everyday file work on Linux is mostly finding things, copying or moving them, deleting what you no longer need, and creating links. These are the commands I use for that.

Replace the example filenames and paths with your own.

## Find files and commands

`find` walks the filesystem live. `locate` searches an index, so it is faster, but the index can be stale. `which` shows where a command's executable lives.

On Ubuntu, install `plocate` if `locate` is missing. Run `sudo updatedb` to refresh the index if a file you just created does not show up.

```bash
find /home -name "filename.txt"
locate filename.txt
which cat
```

## Copy, move, and rename

`cp` leaves the original in place. `mv` can either move a file or rename it, depending on the destination.

```bash
cp source.txt destination.txt
mv source.txt /home/user/documents/
mv oldname.txt newname.txt
```

## Delete files and directories

`rm` deletes a file. `rmdir` removes an empty directory. `rm -R` removes a directory and everything inside it. Be careful: files removed from the command line usually do not go to a trash folder.

```bash
rm filename.txt
rmdir directoryname
rm -R directoryname
```

## Links

A hard link points at the same inode and data as the original file:

```bash
ln source.txt hardlink.txt
```

A symbolic link points at a path, and it breaks if that target is removed:

```bash
ln -s source.txt symbolic_link
```

## Checks

```bash
ls -l
ls -li
cat destination.txt
```

Copied and moved files should appear where you put them, and deleted files should be gone. `ls -l` shows the target of a symbolic link. Hard-linked files share an inode number in `ls -li`. `cat` is a quick way to confirm a text file still has the contents you expect.
