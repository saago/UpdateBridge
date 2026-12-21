# Setting up UpdateBridge

## 1. Build once (internet-connected Windows PC)

Needs Python 3.11 or newer from python.org.

```
cd <source-folder>
build\build_windows.bat
```

This runs the tests, then makes `dist\UpdateBridge\UpdateBridge.exe` and `dist\UpdateBridge-<version>-win64.zip`.
No Python is needed on the machines that run the exe.

## 2. Internet side

0. First check the vendor sites are reachable from that PC. In PowerShell, from the unzipped setup folder:
   `powershell -ExecutionPolicy Bypass -File .\check_vendor_access.ps1`
   It prints PASS or FAIL for each Dell, HP, ASUS and Lenovo host and saves `vendor-access-result.txt`. If a proxy is needed and
   isn't picked up from Windows settings, add `-Proxy http://proxy:8080`. Fix any FAIL with whoever runs the proxy or
   firewall before going on.
1. Unzip `UpdateBridge-<version>-win64.zip` on the machine that has internet access and can write to the transfer share.
2. Allow these hosts through the web proxy / firewall (HTTPS):
   - `downloads.dell.com` (Dell catalogs and packages)
   - `hpia.hpcloud.hp.com` (HP model list and reference files)
   - `ftp.hp.com` (HP SoftPaqs and release notes)
   - `www.asus.com` and `dlcdnets.asus.com` (ASUS support APIs and packages)
   - `pcsupport.lenovo.com` and `download.lenovo.com` (Lenovo model lists and packages)
   - `www.catalog.update.microsoft.com` and `*.download.windowsupdate.com` (manual Microsoft KB search and downloads)
3. Run `UpdateBridge.exe`, add models (the **Add…** window asks what to download for them: BIOS / firmware / drivers /
   software and Windows 11 / 10, or server package formats; **Change downloads…** edits that per model later),
   set the transfer path on **Settings**. **Build batches in** fills itself with a
   folder next to it (`<transfer path>-staging`). Each batch is written there and moved into the watched folder in one
   step once it's complete, so the transfer system never picks up half a batch. The Settings tab warns if it's inside
   the watched folder.
   **If the transfer system takes each file as it appears** (scans it, passes it on, deletes it), and especially if
   it watches subfolders too, set **Build batches in** to a folder on this PC instead, e.g.
   `C:\ProgramData\DriverSync\staging`. Each batch is then built there and copied in with the package files first
   and `manifest.json` last; the closed side ignores a batch until its manifest arrives, and waits up to 24 hours
   (`wait_for_files_hours` in `offline.json`) for any file that arrives after it. Then press **Check for updates now**.
   The first run downloads vendor catalogs and every current package for your models, so it takes a while.
4. **When it runs:** Settings → **Check and download on** picks the days and hours (Friday and Saturday, all day, by
   default) and **Inside that time, every** how often it checks (6 h by default; 0 means once a day). It never runs
   outside those days, except when you press **Check for updates now**.
5. To run without anyone logged in: **Sync → Run on a schedule even when closed…** creates a Windows task for your
   account that follows the same days and hours. Press it again after changing the schedule. For a service account
   instead, create the task yourself:
   `schtasks /Create /TN "DriverSync online sync" /SC WEEKLY /D FRI,SAT /ST 00:00 /RI 360 /DU 0024:00 /RU <account> /TR "\"C:\Tools\UpdateBridge\UpdateBridge.exe\" sync --config C:\ProgramData\DriverSync\online.json"`
   (the account needs write access to the transfer share).

Settings live in `C:\ProgramData\DriverSync\online.json`, the download cache and history in
`C:\ProgramData\DriverSync\online-cache\`, logs in `C:\ProgramData\DriverSync\logs\`. These data paths remain
unchanged for compatibility with existing installations.

## 3. Closed network

**Quickest: the closed-network package.** Bring `UpdateBridge-Closed-<version>.zip` across, unzip it and double-click
`Install.cmd` (it asks for admin rights so the program goes to Program Files). The first time it asks for the inbox
and repository folders, and remembers them in the package's `closed-settings.json`. It then copies the program,
writes the settings, makes the desktop shortcuts **UpdateBridge - Closed network** and **Drivers by model**, and creates
the scheduled import task. For a new version, unzip the new package and run `Install.cmd` again: the machine's
settings are kept. `Reconfigure.cmd` asks for the folders again. Fill in `closed-settings.json` once (or copy it
from a package you already used) and nothing is asked at all.

By hand instead:

1. Bring `UpdateBridge-<version>-win64.zip` across the same way the driver batches go.
2. Unzip on a machine that can read the inbox (where batches arrive) and write the repository share.
3. Run `UpdateBridge.exe offline`, set **Inbox** and **Repository** on **Settings**.
   The inbox may be shared with other deliveries: UpdateBridge only looks inside `<inbox>\DriverSync\` (the transfer-folder name is retained for compatibility) and only
   takes batches whose manifest it wrote. Everything else is left alone. Imported and rejected batches go to
   `<inbox>\DriverSync\_imported\` and `_rejected\`.
   **Import from a folder…** (Incoming batches) imports batches from any folder you pick, e.g. a device folder
   copied to a USB stick, and leaves the files where they are. Command line: `UpdateBridge.exe import --from <folder>`.
4. **Import and clean up on** (Settings) sets the days and hours for imports and automatic clean-up, Friday and
   Saturday by default, and **Inside that time, every** how often it looks for new batches (60 min by default; 0 turns
   automatic imports off). **Import on a schedule even when closed…** creates a Windows task running
   `UpdateBridge.exe import` on the same days and hours; press it again after changing them.
5. Give technicians read access to the repository share; they use `Latest\` and `inventory.html`.
6. **Share & clean up → Scan the share** to see what's already there. If older driver folders live elsewhere on the
   share, list them under **Also check these folders** in Settings. Review the list, untick anything you want to keep,
   then **Remove ticked items…**. Removed files wait in `_Removed\` for 7 days; every removal is in `cleanup-log.csv`.
7. **Clean up automatically after each import** is on by default: only the newest version of each driver is kept
   (pinned versions stay). Untick it in Settings if you'd rather review each clean-up first.
   The account running the import task needs delete rights on the share.

## 4. Optional: tamper check across the gap

Type the same **Shared batch key** on both sides. Every batch then carries an HMAC of its manifest, and the closed
side refuses batches without a matching one. The SHA-256 checks and vendor signature checks apply either way.

## 5. Command line

```
UpdateBridge.exe sync [--no-export] [--config file]     one sync run
UpdateBridge.exe import [--config file]                 one import run (+ clean-up if turned on)
UpdateBridge.exe cleanup [--apply] [--config file]      list what clean-up would remove; --apply removes it
UpdateBridge.exe refresh-models                         update the model picker lists
UpdateBridge.exe offline                                closed-network window
```
Exit code 1 means something failed or was rejected (details in the log).

## 6. Microsoft KB downloads

Use **Windows updates** on the internet side to search a KB, select the exact Catalog results, choose the destination
OS folder, and send them through the existing transfer path. Check titles, architecture, build compatibility and
prerequisites yourself; the destination OS selector does not filter or validate manual results. Select and save
automatic OS targets to check on the normal sync schedule for the newest security-classified cumulative OS update
and standalone servicing stack update by Catalog last-updated date. Preview updates are excluded. Automatic checks
may not find an SSU if it is combined with the cumulative update; they cannot identify separate ESU packages or
verify applicability or ESU eligibility. ESU updates can require separate licensing. This feature does not install
updates. Catalog file digests are verified on download; `.msu` files do not receive an independent Authenticode
signature check in UpdateBridge. Configure the shared batch key on both sides to authenticate manifests in transit.
Deploy the updated program to **both** sides before importing Microsoft batches.

Each OS has a separate folder under `<transfer path>\DriverSync\Microsoft <OS>\`; each batch inside it includes
its manifest, so copy the complete batch when transferring it. After import, packages can be browsed under
`<repository>\Latest\Microsoft\<OS>\`. The selected OS folder and an open-folder button are shown on the
Windows updates tab. Downloads remain in the cache if no transfer path is set.
