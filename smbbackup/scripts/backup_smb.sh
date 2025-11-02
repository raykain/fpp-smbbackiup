#!/usr/bin/env bash
chmod 600 "$TMP_CRED"
fi


# Validate
if [[ -z "$HOST" || -z "$SHARE" ]]; then
echo "[$(date -Is)] ERROR: host and share are required" | tee -a "$LOG_FILE"
exit 3
fi


CRED_OPT=""
if [[ -n "$TMP_CRED" ]]; then
CRED_OPT=",credentials=$TMP_CRED"
elif [[ -f "$CRED_FILE" ]]; then
CRED_OPT=",credentials=$CRED_FILE"
else
echo "[$(date -Is)] ERROR: No credentials file present and no --user/--pass provided" | tee -a "$LOG_FILE"
exit 4
fi


MNT_POINT="$MNT_BASE/${HOST//\//_}_${SHARE}"
mkdir -p "$MNT_POINT"


# Attempt mount
OPTS="rw,vers=${SMB_VER},iocharset=utf8,uid=$(id -u fpp),gid=$(id -g fpp),file_mode=0644,dir_mode=0755${CRED_OPT}"
if [[ -n "$EXTRA_OPTS" ]]; then
OPTS="$OPTS,$EXTRA_OPTS"
fi


if mountpoint -q "$MNT_POINT"; then
echo "[$(date -Is)] INFO: $MNT_POINT already mounted" | tee -a "$LOG_FILE"
else
echo "[$(date -Is)] INFO: Mounting //${HOST}/${SHARE} to $MNT_POINT with opts: $OPTS" | tee -a "$LOG_FILE"
mount -t cifs "//${HOST}/${SHARE}" "$MNT_POINT" -o "$OPTS"
fi


# Test-only branch
if [[ $TEST_ONLY -eq 1 ]]; then
echo "[$(date -Is)] INFO: Test mount successful" | tee -a "$LOG_FILE"
umount "$MNT_POINT" || true
[[ -n "$TMP_CRED" ]] && rm -f "$TMP_CRED"
exit 0
fi


# Build target path
TARGET_BASE="$MNT_POINT"
if [[ -n "$REMOTE_SUBDIR" ]]; then
TARGET_BASE="$TARGET_BASE/$REMOTE_SUBDIR"
fi
mkdir -p "$TARGET_BASE"


case "$MODE" in
mirror)
TARGET_DIR="$TARGET_BASE/fpp_mirror"
mkdir -p "$TARGET_DIR"
echo "[$(date -Is)] INFO: rsync mirror from $LOCAL_DIR to $TARGET_DIR" | tee -a "$LOG_FILE"
rsync -a --delete "$LOCAL_DIR/" "$TARGET_DIR/" | tee -a "$LOG_FILE"
;;
dated)
TS=$(date +%F_%H%M%S)
TARGET_DIR="$TARGET_BASE/fpp_$TS"
mkdir -p "$TARGET_DIR"
echo "[$(date -Is)] INFO: rsync archive from $LOCAL_DIR to $TARGET_DIR" | tee -a "$LOG_FILE"
rsync -a "$LOCAL_DIR/" "$TARGET_DIR/" | tee -a "$LOG_FILE"
;;
*)
echo "[$(date -Is)] ERROR: Unknown mode $MODE" | tee -a "$LOG_FILE"; umount "$MNT_POINT"; exit 5 ;;
fi


sync
umount "$MNT_POINT" || true
[[ -n "$TMP_CRED" ]] && rm -f "$TMP_CRED"
echo "[$(date -Is)] INFO: Backup complete -> $TARGET_DIR" | tee -a "$LOG_FILE"