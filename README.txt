UpdateBridge source version 1.4.1
The existing packaged executable is still version 1.4.0.

Extract the entire ZIP into a folder. Run Online.cmd on the internet side,
or Offline.cmd on the closed-network side. Do not move UpdateBridge.exe out
of its folder: it needs the accompanying _internal directory.

On the internet side, set Settings > Transfer path. In Windows updates,
select the Windows releases you need and run Check for updates now.
Packages are put in separate OS folders under Transfer path\DriverSync. This
transfer-folder name is retained for compatibility with existing installations.
For closed-network import, transfer complete batch folders including their
manifest.json and optional manifest.json.hmac, not just individual files.

Automatic search does not check installed builds, prerequisites, ESU
licensing or applicability. Optional Preview updates are excluded.
Use manual KB search after verifying the product and architecture.

For details, see README.md and DEPLOY.md.
