#!/usr/bin/env bash
# INC-02: a job leaves one small temp file per message it processes, and never cleans up.
mountpoint -q /mnt/appdata || { echo "run scripts/setup.sh first"; exit 1; }
sudo pkill -f claims-writer 2>/dev/null
sudo bash -c 'cd /mnt/appdata/spool; for i in $(seq 1 2100); do : > msg_$i.tmp 2>/dev/null || break; done'
sudo touch /mnt/appdata/logs/app-$(date +%H%M%S).log 2>&1 | sed 's/^/app: /'
df -h /mnt/appdata | tail -1
echo ">>> $(date +%T) Ticket (P1, app team): 'App fails with No space left on device. But df says the disk is 1% used!'"
echo ">>> Follow RUNBOOK.md INC-02."
