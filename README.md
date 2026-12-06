# disk-full-l2-lab

A quick (20-minute) L2 production support lab on the two classic "disk full" traps:

| Incident | Symptom | Skills |
|---|---|---|
| INC-01 | A colleague deleted the big log, but the disk keeps filling up | `df` vs `du`, `lsof +L1`, `/proc/PID/fd`, `truncate`, logrotate |
| INC-02 | "No space left on device" while `df -h` shows 1% used | `df -i`, inodes, finding the directory with most files, `find -delete` |

Everything happens on a 50 MB disk created inside a file (a loop device mounted at `/mnt/appdata`),
so the VM's real disk is never filled.

## Start (Ubuntu)

```bash
bash scripts/setup.sh                 # creates and mounts the lab disk (2000 inodes on purpose)
bash incidents/01_deleted_log.sh      # read the ticket it prints, investigate
bash incidents/02_inodes.sh
bash scripts/cleanup.sh               # stop the writer, unmount, delete the lab disk
```
Solutions and explanations: `RUNBOOK.md`. Tested on a Multipass Ubuntu VM on an Apple Silicon Mac.
