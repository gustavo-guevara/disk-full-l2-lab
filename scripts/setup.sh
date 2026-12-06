#!/usr/bin/env bash
# Create a small 50 MB disk (a file mounted as a loop device) at /mnt/appdata, so the
# incidents fill this disk and never the VM's real one. Only 2000 inodes, on purpose.
#   bash scripts/setup.sh
set -euo pipefail
IMG=/var/tmp/disk-lab/appdata.img
if mountpoint -q /mnt/appdata; then echo "/mnt/appdata already mounted"; else
  sudo mkdir -p /var/tmp/disk-lab /mnt/appdata
  sudo truncate -s 50M "$IMG"
  sudo mkfs.ext4 -q -F -N 2000 "$IMG"
  sudo mount -o loop "$IMG" /mnt/appdata
fi
sudo mkdir -p /mnt/appdata/logs /mnt/appdata/spool
command -v lsof >/dev/null || sudo apt-get install -y -qq lsof
df -h /mnt/appdata; df -i /mnt/appdata
