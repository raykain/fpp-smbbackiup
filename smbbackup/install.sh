#!/usr/bin/env bash
set -euo pipefail


PLUGIN_DIR="$(cd "$(dirname "$0")" && pwd)"
FPP_MEDIA="/home/fpp/media"
CONFIG_DIR="$FPP_MEDIA/config"
LOG_DIR="/home/fpp/logs"
SCRIPT_DIR="$PLUGIN_DIR/scripts"
DEST_SCRIPT="$FPP_MEDIA/scripts/SMB_Backup.sh"


mkdir -p "$CONFIG_DIR" "$LOG_DIR" "$FPP_MEDIA/scripts"


# Install required packages
if ! command -v mount.cifs >/dev/null 2>&1; then
echo "Installing cifs-utils..."
sudo apt-get update -y
sudo apt-get install -y cifs-utils
fi


if ! command -v jq >/dev/null 2>&1; then
echo "Installing jq..."
sudo apt-get update -y
sudo apt-get install -y jq
fi


# Provide a convenience script callable from Events/Playlists
install -m 0755 "$SCRIPT_DIR/backup_smb.sh" "$FPP_MEDIA/scripts/.smbbackup.internal.sh"
cat > "$DEST_SCRIPT" <<'EOS'
#!/usr/bin/env bash
# Wrapper to call the plugin backup script with config
"/home/fpp/media/scripts/.smbbackup.internal.sh" "$@"
EOS
chmod +x "$DEST_SCRIPT"


echo "SMB NAS Backup plugin installed. Use the plugin UI to configure settings."