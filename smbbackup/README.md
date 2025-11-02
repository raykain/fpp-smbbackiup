# SMB NAS Backup (FPP Plugin)


Back up `/home/fpp/media` (or a directory you choose) to an SMB share with username/password. Choose between a mirror (kept in `fpp_mirror`) or dated archives (folders like `fpp_2025-11-02_1812xx`).


## Install
1. Copy the `smbbackup` folder into `/home/fpp/media/plugins/`.
2. From the FPP UI, restart FPPD (or reboot the Pi).
3. Open **Content Setup → Plugins → SMB NAS Backup**.
4. Fill in Host, Share, Username, Password, optional Remote Subdirectory, and Local Source Directory (defaults to `/home/fpp/media`). Choose backup mode.
5. Click **Save**. You can **Test Mount** and **Run Backup Now**.


The installer places a convenience script at `/home/fpp/media/scripts/SMB_Backup.sh` that you can call from Events/Schedules:


```bash
/home/fpp/media/scripts/SMB_Backup.sh --use-config