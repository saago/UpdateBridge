# DriverSync

Keeps HP and Dell BIOS, firmware and drivers flowing into a closed network, for the models you choose.

```
 Internet side                         transfer share                      Closed network
 ─────────────                         ──────────────                      ──────────────
 DriverSync (online)                                                       DriverSync (offline)
  • you pick models in a list           \\...\outgoing\DriverSync\          • imports each batch
  • reads Dell's and HP's own   ──▶     Dell Precision 7680\         ──▶    • re-checks every SHA-256
    update catalogs on a schedule         2026-12-12 18-30-05 ab12\         • keeps versions per model
  • downloads only what's new              manifest.json (SHA-256s)         • "Latest" folder per model
  • checks hash + Dell/HP signature        Core\..., Network\...            • pin a version, clean up old
```

## What it fetches, and from where

| Vendor | Hardware | Official source used |
|---|---|---|
| Dell | Laptops, desktops, workstations (Precision, Latitude, OptiPlex, Pro, Pro Max …) | `downloads.dell.com/catalog/CatalogPC.cab` (the Dell Command Update catalog) |
| Dell | Servers (PowerEdge R770, R6625, R7625 …) | `downloads.dell.com/catalog/Catalog.cab` (the enterprise catalog OpenManage / Repository Manager use) |
| HP | Laptops, desktops, workstations (EliteBook, ZBook, ProBook …) | `hpia.hpcloud.hp.com/ref/platformList.cab` and per-model reference files (what HP Image Assistant uses) |

Dell and HP are read from their published catalogs. Each package's download URL, version, release date and SHA-256 come from those catalogs.
The model picker is filled from the same catalogs, so new models show up by themselves: nothing about specific
models is hard-coded. A model the catalogs don't list yet can still be added by name.

## How downloads are sorted

Every model gets a **Core** folder plus one folder per device type:

```
Latest\Dell\PowerEdge R7625\
    Core\              BIOS, iDRAC / BMC, management engine, TPM, chipset and other general system drivers
    Network\           wired NICs and FC / converged adapters (their firmware too)
    Storage\           PERC / RAID, HBA, NVMe / SSD / HDD, backplane
    Wireless\  Video\  Audio\  Input & camera\  Docks\  Security\  Software & tools\
```

Firmware for an adapter goes with that adapter, so you can skip folders for hardware a machine doesn't have.
The mapping is one editable file, `folder-rules.json` (in `C:\ProgramData\DriverSync\` on the internet side,
created with the defaults on first use). Each batch carries a copy, so the closed side sorts the same way without
editing anything there. Batches go in a folder per device, then the same folders:
`DriverSync\<Device>\<date time id>\<Folder>\<Name - version>\`. Every device folder is complete on its own:
a driver several devices use is copied into each of them, so a technician can copy one device folder and go.

## Using it

**Before installing:** run `check_vendor_access.ps1` on the internet-side PC (see DEPLOY step 2.0). It tells you
whether that PC can reach every Dell and HP host the tool downloads from.

**Internet side** (`DriverSync.exe`, or `python -m driversync online`)

1. **Models** tab → **Add…** → pick Dell laptops, Dell servers or HP, search (e.g. `R7625`, `Precision 7680`, `MB16250`),
   select, choose **what to download for these models** (BIOS / firmware / drivers / software, Windows 11 and/or 10,
   server package formats), OK. Each model keeps its own choices; **Change downloads…** edits them later for the
   selected models, or sets them back to following the defaults in Settings.
2. **Settings** → set the transfer path, the defaults new models start from (what to fetch, Windows versions,
   server formats), and when it runs: **Check and download on** (Friday and Saturday, all day, by default) and
   how often inside that time (every 6 h). **Build batches in** defaults to `<transfer path>-staging`: batches
   are built there and moved into the watched folder in one step when complete. Keep it on the same share
   (Settings warns if it isn't).
3. **Sync** → **Check for updates now** runs it straight away, any day. While open it checks only on the days and hours
   you picked, and shows the next run. **Run on a schedule even when closed…** creates a Windows scheduled task that
   runs `DriverSync.exe sync` on those same days and hours.
4. **Packages** shows everything it found, its status and which batch it went in. **Send selected again** re-sends a package.
   The Sync tab can open the download cache or the transfer folder. If no transfer path is set, files remain in the
   cache; after setting a transfer path, the next sync sends the pending files.

**Windows updates:** On the **Windows updates** tab, enter a KB number and search Microsoft Update Catalog.
Review the title, product and architecture, select the exact results, choose the destination OS and press
**Download selected and send**. All files for each selected Catalog entry are downloaded, checked against the
Catalog's SHA-256 or SHA-1 digest, and sent in the normal transfer batches. The destination OS is a folder label;
the tool does **not** check applicability, prerequisites, ESU licensing or installed builds. Review each result
before downloading. For scheduled checks, tick the required OS releases under **Automatic Windows updates**.
OS selections save automatically; Settings are saved when a check starts, when the window closes, or with
**Save settings**. Save errors are displayed and the window will not close until corrected. The usual sync schedule
and **Check for updates now** find the most recently updated security-classified OS cumulative update and separate
servicing stack update per selected release. Preview,
dynamic, .NET and non-x64 results are excluded. No Windows targets are selected by default. The Catalog's
last-updated date, not the installed build or applicability, determines "latest"; ties fail for manual review.
Separate SSUs might not exist because they are combined with cumulative updates. The tool cannot reliably
identify separate ESU packages or check ESU eligibility, licensing, prerequisites or whether a machine needs an
update. Consult Microsoft guidance and use manual KB search where appropriate. Catalog search depends on the
website's HTML and can stop working if Microsoft changes it.

The OS selector offers Windows 10 releases 1809 through 22H2, Windows 11 releases 21H2 through 25H2, and
Windows Server 2016, 2019, 2022 and 2025 (x64). Build numbers identify release families, not the installed
revision (for example 19045.2006). Microsoft may stop publishing updates for an edition or release; a selection
does not imply support, eligibility or availability.

Windows transfer batches are separated by OS. For example, with transfer path `D:\WindowsUpdate_and_Drivers`:

```
D:\WindowsUpdate_and_Drivers\DriverSync\
  Microsoft Windows 10 22H2 (19045) x64\<batch>\...
  Microsoft Windows 10 1909 (18363) x64\<batch>\...
  Microsoft Windows 11 23H2 (22631) x64\<batch>\...
  Microsoft Windows Server 2019 x64\<batch>\...
  Microsoft Windows Server 2022 x64\<batch>\...
```

Each OS folder contains its own complete batches, including manifests required for the closed-side import.
The Windows updates tab displays the path for the selected OS and can open it. After import, browse
`<repository>\Latest\Microsoft\<OS>\...`. For manual KB downloads the OS folder follows your selection, not an
automatic applicability check; select the correct Catalog entry and destination.

The batch SHA-256 detects changes in transit; configure the shared batch key on both sides to authenticate the
manifest. Catalog digest checks are not equivalent to an independent Authenticode signature check for `.msu`
files. Windows updates are not installed or licensed by DriverSync.

**Closed network** (`DriverSync.exe offline`)

1. **Settings** → inbox (where batches arrive) and repository folder.
2. **Incoming batches** → **Import now**, or automatically on the days and hours set in **Import and clean up on**
   (Friday and Saturday by default, every 60 min inside that window). Anything whose hashes don't match is moved to
   `inbox\_rejected\` with a `REJECTED.txt` saying why.
3. **Versions by model** → pick a model to see each component, the version in use, older versions; **pin** a version to
   hold back an update, **Copy to…** for a USB stick.
4. Technicians without the tool browse `\\repo\Latest\<Vendor>\<Model>\Core\` (and `Network\`, `Storage\` …) or open `inventory.html`.
5. **Share & clean up** → **Scan the share** shows everything on the repository share and in any extra folders you list
   in Settings:
   - packages DriverSync imported, which are older than the one in use, and any with missing files;
   - driver files people put there by hand. It works out the component and version from the file name (or the `.cva`
     next to an HP SoftPaq) and marks a file older when the same folder has a newer copy, or when DriverSync has
     imported a newer version of that exact package. Files it can't identify are listed and never touched.

   Everything that can go is listed, ticked, with its size and the reason. **Remove ticked items…** asks first, moves
   them to `_Removed\<date>\` on the share (deleted for good after 7 days, set in Settings) and writes each one to
   `cleanup-log.csv` (when, who, what, where, why). By default the newest version of each component is kept, plus
   anything pinned or in use. Once you trust it, tick **Clean up automatically after each import** in Settings.

## Code layout

```
driversync/
  vendors/dell.py, vendors/hp.py   catalog readers (streamed, the Dell catalogs are hundreds of MB)
  online.py                        model matching, newest-per-component, downloads, export
  fetch.py                         HTTP with resume, 5 tries, long waits, SHA-256/MD5 checks
  signature.py                     Authenticode check via PowerShell (Windows)
  cab.py                           opens .cab catalogs (expand.exe on Windows)
  transfer.py                      batch folders + manifest (+ optional HMAC)
  repo.py                          closed-side import, versions, pins, Latest tree, reports
  groups.py                        Core / Network / Storage … folder rules (folder-rules.json)
  share.py                         scans the share, identifies loose driver files, clean-up + log
  state.py                         online-side SQLite (what was seen / downloaded / sent)
  gui/online.py, gui/offline.py    PySide6 windows
  schedule.py                      run days + hours window, next run, Windows task trigger
  cli.py                           sync / import / cleanup / refresh-models for scheduled tasks
tests/                             41 tests incl. a fake Dell/HP server and tamper tests
build/build_windows.bat            builds DriverSync.exe with PyInstaller
docs/screenshots/                  how the windows look
check_vendor_access.ps1            checks this PC can reach the Dell and HP download hosts
```

Run tests: `python -m pip install -r requirements.txt` then `python -m pytest -q tests`.
