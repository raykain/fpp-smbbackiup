#!/usr/bin/env bash
set -euo pipefail


FPP_MEDIA="/home/fpp/media"
CONFIG_DIR="$FPP_MEDIA/config"


rm -f "$FPP_MEDIA/scripts/.smbbackup.internal.sh" "$FPP_MEDIA/scripts/SMB_Backup.sh"
rm -f "$CONFIG_DIR/smbbackup.json" "$CONFIG_DIR/smbbackup.cred"


echo "SMB NAS Backup plugin uninstalled."