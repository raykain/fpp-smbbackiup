<?php
];
write_config($CONF_JSON, $data);
write_creds($CRED_FILE, $data['username'], $data['password']);
$defaults = $data;
$msg = 'Saved configuration.';
}
if (isset($_POST['run_now'])) {
$cmd = escapeshellcmd($RUNNER) . ' --use-config';
$output = [];
$rc = 0;
exec($cmd . ' 2>&1', $output, $rc);
$msg = 'Backup started. Exit code: ' . $rc . '<br><pre>' . htmlspecialchars(implode("\n", $output)) . '</pre>';
}
if (isset($_POST['test_mount'])) {
$cmd = escapeshellcmd($RUNNER) . ' --use-config --test-mount';
$output = [];
$rc = 0;
exec($cmd . ' 2>&1', $output, $rc);
$msg = 'Test mount exit code: ' . $rc . '<br><pre>' . htmlspecialchars(implode("\n", $output)) . '</pre>';
}
}
?>
<!DOCTYPE html>
<html>
<head>
<meta charset="utf-8" />
<title>SMB NAS Backup</title>
<style>
body { font-family: sans-serif; margin: 1rem 2rem; }
label { display:block; margin-top: .5rem; font-weight: 600; }
input[type=text], input[type=password], select { width: 480px; max-width: 90%; padding: .35rem; }
.row { margin: .4rem 0; }
.btn { padding: .4rem .8rem; margin-right: .4rem; }
.muted { color: #666; }
.msg { background: #eef7ee; padding: .5rem; border: 1px solid #c6e6c6; margin: .5rem 0; }
</style>
</head>
<body>
<h2>SMB NAS Backup</h2>
<p class="muted">Configure and run backups of your FPP media/config to an SMB share (NAS). Credentials are stored in <code>/home/fpp/media/config/smbbackup.cred</code> with 0600 permissions.</p>
<?php if ($msg): ?>
<div class="msg"><?php echo $msg; ?></div>
<?php endif; ?>
<form method="post">
<div class="row"><label>NAS Host / IP</label>
<input type="text" name="host" value="<?php echo htmlspecialchars($defaults['host']); ?>" required></div>
<div class="row"><label>SMB Share Name</label>
<input type="text" name="share" placeholder="e.g. backups" value="<?php echo htmlspecialchars($defaults['share']); ?>" required></div>
<div class="row"><label>Username</label>
<input type="text" name="username" value="<?php echo htmlspecialchars($defaults['username']); ?>" required></div>
<div class="row"><label>Password</label>
<input type="password" name="password" value="<?php echo htmlspecialchars($defaults['password']); ?>" required></div>
<div class="row"><label>Remote Subdirectory (optional)</label>
<input type="text" name="remote_subdir" placeholder="e.g. fpp/ray" value="<?php echo htmlspecialchars($defaults['remote_subdir']); ?>"></div>
<div class="row"><label>Local Source Directory</label>
<input type="text" name="local_dir" value="<?php echo htmlspecialchars($defaults['local_dir']); ?>" required></div>
<div class="row"><label>Backup Mode</label>
<select name="mode">
<option value="mirror" <?php echo $defaults['mode']==='mirror'?'selected':''; ?>>Mirror (rsync --delete)</option>
<option value="dated" <?php echo $defaults['mode']==='dated'?'selected':''; ?>>Dated archive folder (YYYY-MM-DD_HHMMSS)</option>
</select>
</div>
<div class="row"><label>SMB Protocol Version</label>
<select name="smb_version">
<option value="3.0" <?php echo $defaults['smb_version']==='3.0'?'selected':''; ?>>3.0</option>
<option value="2.1" <?php echo $defaults['smb_version']==='2.1'?'selected':''; ?>>2.1</option>
<option value="2.0" <?php echo $defaults['smb_version']==='2.0'?'selected':''; ?>>2.0</option>
<option value="1.0" <?php echo $defaults['smb_version']==='1.0'?'selected':''; ?>>1.0 (legacy)</option>
</select>
</div>
<div class="row"><label>Extra mount options (optional)</label>
<input type="text" name="extra_opts" placeholder="e.g. noserverino,sec=ntlmssp" value="<?php echo htmlspecialchars($defaults['extra_opts']); ?>"></div>


<div class="row">
<button class="btn" type="submit" name="save" value="1">Save</button>
<button class="btn" type="submit" name="test_mount" value="1">Test Mount</button>
<button class="btn" type="submit" name="run_now" value="1">Run Backup Now</button>
</div>
</form>


<p class="muted">Log: <code><?php echo htmlspecialchars($LOG_FILE); ?></code></p>
</body>
</html>