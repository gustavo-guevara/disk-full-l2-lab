#!/usr/bin/env bash
# Stop the writer, unmount and delete the lab disk.
sudo pkill -f claims-writer 2>/dev/null
sleep 1
mountpoint -q /mnt/appdata && sudo umount /mnt/appdata
sudo rm -f /var/tmp/disk-lab/appdata.img
echo "lab disk removed"
