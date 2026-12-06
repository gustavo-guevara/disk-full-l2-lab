#!/usr/bin/env bash
# INC-01: an app writes its log (debug left on). The disk fills up; a colleague "fixes" it with rm.
mountpoint -q /mnt/appdata || { echo "run scripts/setup.sh first"; exit 1; }
sudo pkill -f claims-writer 2>/dev/null
sudo rm -f /mnt/appdata/logs/app.log
# the "app": opens its log once (fd 3) and writes 1 MB per second to it
sudo nohup bash -c 'exec -a claims-writer bash -c "exec 3>>/mnt/appdata/logs/app.log; while true; do head -c 1048576 /dev/zero | tr \"\\0\" x >&3; sleep 1; done"' >/dev/null 2>&1 &
sleep 10
df -h /mnt/appdata | tail -1
echo ">>> A colleague saw the disk filling up and ran: rm /mnt/appdata/logs/app.log"
sudo rm /mnt/appdata/logs/app.log
sleep 2
echo ">>> $(date +%T) Ticket (P2, monitoring): 'Disk alarm on /mnt/appdata. We already deleted the big log, but usage keeps going up.'"
echo ">>> Follow RUNBOOK.md INC-01. It fills up in about 30 seconds."
