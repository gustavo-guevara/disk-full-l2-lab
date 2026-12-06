# RUNBOOK — "Disk full" on /mnt/appdata

Two incidents, two traps. In every disk ticket, check **both**:
```bash
df -h /mnt/appdata      # bytes: how much space is used
df -i /mnt/appdata      # inodes: how many files can still be created
```

---

## INC-01 · "We deleted the big log, but usage keeps going up"

**Evidence.**
```bash
df -h /mnt/appdata                 # 100% used, 43M
sudo du -sh /mnt/appdata           # 24K  <- df and du don't match
sudo lsof +L1 /mnt/appdata         # open files with fewer than 1 link = deleted but still open
#  bash  38252 root  3w  REG  7,3  46604288  0  13  /mnt/appdata/logs/app.log (deleted)
```
- `df` asks the filesystem how many blocks are in use. `du` adds up the files it can **see** in directories.
- `rm` only removes the **name** from the directory. While a process keeps the file open, its data stays on
  disk and the process keeps writing to it. Space comes back only when the last process closes it.
- `NLINK 0` = no name left. `3w` = file descriptor 3, open for writing. The `sleep` line is the same file,
  inherited by a child process.
- Ignore `(deleted)` lines on other devices (e.g. binaries replaced by an upgrade while still running):
  check the DEVICE column.

**Fix without stopping the app:** empty the file through the descriptor the process still holds:
```bash
sudo ls -l /proc/<PID>/fd/            # 3 -> /mnt/appdata/logs/app.log (deleted)
sudo truncate -s 0 /proc/<PID>/fd/3
df -h /mnt/appdata                    # back to ~1%
```
Or restart the service: it closes the file and the space is released.

**Prevention.** Never `rm` a log that a process has open: `truncate -s 0 file` (or `: > file`) empties it in place.
Use `logrotate` with `copytruncate`, or have it signal the app to reopen its log. Turn debug logging back off.

---

## INC-02 · "No space left on device", but `df -h` says 1%

**Evidence.**
```bash
sudo touch /mnt/appdata/logs/x.log      # No space left on device
df -h /mnt/appdata                      # 96K used of 46M -> 1%
df -i /mnt/appdata                      # IUsed 2000 of 2000 -> 100%
```
Every file, even an empty one, needs an **inode** (the record with its owner, permissions, dates and where its
data lives). This filesystem was created with only 2000. Space is free, but no new file can be created.

**Which directory?**
```bash
sudo bash -c 'cd /mnt/appdata; for d in */; do echo "$(find "$d" -xdev | wc -l) $d"; done | sort -rn'
#  1988 spool/
```
**Fix.**
```bash
sudo find /mnt/appdata/spool -name 'msg_*.tmp' -delete      # in production: add -mtime +7 / -mmin +60
df -i /mnt/appdata                                          # back to ~1%
```
`find -delete` instead of `rm spool/*`: with hundreds of thousands of files, `rm *` fails with
`Argument list too long`.

**Prevention.** The job must delete its temp files; add a scheduled cleanup (cron / systemd timer) and an
inode alert, not only a disk-space alert.

---

## Cheat sheet

| Symptom | Command | Cause | Fix |
|---|---|---|---|
| Deleted a log, `df` doesn't go down | `df` vs `du`, `lsof +L1` | Deleted file still open | `truncate -s 0 /proc/PID/fd/N` or restart the service |
| "No space left", `df -h` low | `df -i` | Inodes exhausted by many small files | `find ... -delete`, scheduled cleanup |

Reset: `bash scripts/cleanup.sh && bash scripts/setup.sh`.
