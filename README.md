# 🔄 UpdateBridge 1.5.1

<div align="center">

**Stage Dell, HP, ASUS, Lenovo, and Microsoft updates for a closed or air-gapped network.**

[![Platform](https://img.shields.io/badge/platform-Windows-0078D4?logo=windows&logoColor=white)](https://www.microsoft.com/windows)
[![UI](https://img.shields.io/badge/UI-PySide6-41CD52?logo=qt&logoColor=white)](https://wiki.qt.io/Qt_for_Python)
[![Version](https://img.shields.io/badge/version-1.5.1-blue)](./DEPLOY.md)

[![Ko-fi](https://img.shields.io/badge/☕_Buy_Me_a_Coffee-F16061?style=for-the-badge&logo=ko-fi&logoColor=white)](https://ko-fi.com/netanelelhadad)

</div>

---

## ✨ What UpdateBridge does

UpdateBridge bridges the gap between vendor update catalogs and machines that cannot access the internet:

- 🖥️ Downloads Dell BIOS, firmware, and drivers
- 🖨️ Downloads HP BIOS, firmware, and SoftPaq packages
- 💻 Downloads ASUS and Lenovo PC drivers, firmware, and BIOS packages
- 🎮 Manually selects NVIDIA and AMD graphics drivers for Windows 10 or 11 x64
- 🧩 Manually selects ASUS, MSI and revision-specific Gigabyte motherboard drivers
- 💻 Searches Acer computer models for individually selected drivers
- 🪟 Downloads selected Microsoft Windows cumulative and servicing stack updates
- 📦 Organizes packages by device, component, and operating system
- 🔐 Verifies checksums and optional HMAC signatures in transfer manifests
- 🗃️ Imports packages, maintains a `Latest` repository, and tracks versions
- 📌 Supports pinned versions and controlled cleanup

> [!NOTE]
> UpdateBridge does not install downloaded updates or perform Microsoft applicability/licensing checks.

---

## 🧭 Two-sided workflow

```text
Internet-side PC                     Transfer share                     Closed network
─────────────────                    ──────────────                     ──────────────
┌────────────────┐                   ┌───────────────┐                 ┌────────────────┐
│ UpdateBridge   │ ── catalogs ──▶  │ HMAC manifest │ ── transfer ─▶ │ UpdateBridge   │
│ Online mode    │                  │ Device/OS     │                │ Offline mode   │
│                │ ── packages ──▶  │ package files │ ── transfer ─▶ │ Import + verify│
└────────────────┘                   └───────────────┘                 └────────────────┘
                                                                              │
                                                                              ▼
                                                                       Latest repository
```

| Side | Launch command | Purpose |
|---|---|---|
| 🌐 Internet | `Ready-Online-1.5.1-updated\Online.cmd` | Select models, check catalogs, download updates, and build batches |
| 🔒 Closed network | `Ready-Closed-1.5.1\Install.cmd` | Install the closed-network app to import and organize packages |

---

## 📥 Quick start

> [!WARNING]
> A locally built executable was detected as `Trojan:Win32/Wacatac.B!ml` by Microsoft Defender and could not be run.
> Have your security team investigate and approve the executable before distributing it. Packaging it in a ZIP
> does not resolve the detection. The executable and both launchers in the outer folder are older and do not contain
> the current features. Use the prepared 1.5.1 folders below after approval.

### 1. Prepare the folders

After security approval, use `Ready-Online-1.5.1-updated` on the internet side and transfer the complete
`Ready-Closed-1.5.1` folder to the closed network. Keep `UpdateBridge.exe` together with its `_internal` directory.
The updated online folder includes the history, cache and stop controls; the earlier `Ready-Online-1.5.1` folder
does not.

```text
UpdateBridge\
├── UpdateBridge.exe
└── _internal\
```

### 2. Prepare the internet-side PC

From `Ready-Online-1.5.1-updated`, run:

```powershell
powershell -ExecutionPolicy Bypass -File .\check_vendor_access.ps1
```

Allow access to the required hosts through the firewall or web proxy:

| Vendor | Hosts |
|---|---|
| Dell | `downloads.dell.com` |
| HP | `hpia.hpcloud.hp.com`, `ftp.hp.com` |
| ASUS | `www.asus.com`, `dlcdnets.asus.com` |
| Lenovo | `pcsupport.lenovo.com`, `download.lenovo.com` |
| Microsoft | `www.catalog.update.microsoft.com`, `*.download.windowsupdate.com` |
| NVIDIA | `www.nvidia.com`, `gfwsl.geforce.com`, NVIDIA download hosts |
| AMD | `www.amd.com`, `drivers.amd.com` |
| MSI | `www.msi.com`, `download.msi.com` and its download redirects |
| Gigabyte | `www.gigabyte.com`, `download.gigabyte.com` |
| Acer | `www.acer.com`, `global-download.acer.com` |

Add `-Proxy http://proxy:8080` to the vendor-access check if Windows proxy settings are not picked up automatically.

### 3. Run online mode

1. Run `Ready-Online-1.5.1-updated\Online.cmd`.
2. Open **Models** and select Dell, HP, ASUS, or Lenovo hardware.
3. Choose the package types and Windows versions to download.
4. Set the **Transfer path** under **Settings**.
5. Use **Check for updates now** for an immediate run.

> [!TIP]
> Use **Build batches in** to stage completed batches before publishing them to the watched transfer folder.

### 4. Transfer and import

Transfer complete batch folders, including `manifest.json` and any `manifest.json.hmac` file.

On the closed-network PC:

1. Run `Install.cmd` from the transferred `Ready-Closed-1.5.1` folder and open its
   **UpdateBridge - Closed network** shortcut.
2. Set **Inbox** and **Repository** under **Settings**.
3. Open **Incoming batches** and select **Import now**.
4. Browse the result through **Latest** or `inventory.html`.

---

## 🖥️ Supported update sources

| Vendor | Hardware | Catalog source |
|---|---|---|
| Dell | Latitude, OptiPlex, Precision, Pro, Pro Max, and more | Dell Command Update catalogs |
| Dell | PowerEdge servers | Enterprise OpenManage catalog |
| HP | EliteBook, ZBook, ProBook, ProDesk, and more | HP Image Assistant catalogs |
| ASUS | Laptops and desktops | ASUS official support APIs |
| Lenovo | Laptops, desktops, and all-in-ones | Lenovo official support APIs |
| Microsoft | Windows 10, Windows 11, and Windows Server | Microsoft Update Catalog |
| NVIDIA | Graphics cards, manual selection | NVIDIA driver lookup |
| AMD | Graphics cards, manual selection | AMD graphics support catalog |
| ASUS | Motherboards, manual selection | ASUS support APIs |
| MSI | Motherboards, manual selection | MSI support APIs |
| Gigabyte | Motherboards, manual selection | Revision-specific official support page |
| Acer | Computers, manual selection | Acer model search and support pages |

The model picker is populated from vendor model lists. ASUS and Lenovo models can also be added manually by entering an ASUS model code or Lenovo support URL.

Set the transfer path, open **Manual drivers**, enter a computer name, load the official model
list, select the exact hardware and Windows version, then tick and send individual drivers. Use **Show newest
version of each driver** to hide older versions with matching names and categories. Review the results: vendor
names and versions can differ, and packages without a comparable version remain visible. Only visible, checked
drivers are sent; hidden checks return when the filter is turned off. For Acer, enter the
model name and choose the exact search result. For Gigabyte, paste the official motherboard support URL including
the exact revision and `/support` before loading the model.
Review motherboard revision and driver notes carefully. Repeat with the same name
to put batches from different vendors in the same `DriverSync\<computer>` transfer folder. The closed
repository still separates vendors under `Latest\<Vendor>\<computer>`. Selection is manual, including
retries and resends. NVIDIA returns up to 20 WHQL drivers; known AMD web/auto-detect installers are excluded.
Verify hardware, OS, OEM compatibility and offline installation requirements yourself.

While loading models, the status line shows the current step, elapsed time and time since the last update.
The animated bar indicates an operation is pending, not a transfer percentage. If no updates arrive for
30 seconds, the connection may be slow or stalled; a network or catalog error is shown when the operation fails.

ASRock and Panasonic, Samsung, Microsoft Surface, Sony, Xiaomi and Huawei PCs have **official website links
only**; downloads from those sites are not integrated. Existing Dell, HP, ASUS and Lenovo PC sync is unchanged.
Authenticode checks remain governed by the settings on each side; failed checks block transfer/import when enabled.
Motherboard ZIP files are frequently unsigned and may be rejected even with a matching vendor SHA-256; no check is
automatically disabled. Use a shared HMAC key on both sides to authenticate transfer manifests. Both sides need a
1.5.0 or later build to recognize MSI, Gigabyte and Acer; the older executable in the outer folder is unchanged.

---

## 🗂️ Repository layout

Each device receives an independent, complete set of folders:

```text
Latest\
└── Dell\
    └── Precision 7680\
        ├── Core\
        ├── Network\
        ├── Storage\
        ├── Wireless\
        ├── Video\
        ├── Audio\
        ├── Input & camera\
        ├── Docks\
        ├── Security\
        └── Software & tools\
```

Windows updates are separated by destination operating system:

```text
Microsoft\
├── Microsoft Windows 10 22H2 (19045) x64\
├── Microsoft Windows 11 23H2 (22631) x64\
├── Microsoft Windows Server 2019 x64\
└── Microsoft Windows Server 2022 x64\
```

Folder mapping is controlled by `folder-rules.json`. It is created under `C:\ProgramData\DriverSync\` on first use and included in each batch for consistent sorting on the closed side. The `DriverSync` data-folder name is retained for compatibility with existing installations.

The transfer share continues to use a `DriverSync` subfolder so existing online/offline installations and inbox routing keep working after the product rename.

### Download history and local cache

The **Packages** tab shows download history stored in `state.db`, not just files currently on disk. Deleting a
downloaded file does not remove its row. The following actions require confirmation:

- **Packages → Clear download history…** removes package and run records, including sent Windows update tracking.
  Cached files, settings and transfer batches remain. Automatic checks may download or send updates again.
- **Packages → Clear full cache…** removes managed package files, partial downloads, catalogs and the model index.
  History, settings, transfer batches and unrelated files in the cache root remain. Pending files may need to be
  downloaded again; deleting the cache alone does not remove history rows.

On the internet side, open **Sync → Clean sent downloads…**. After confirmation, UpdateBridge removes tracked local
copies of drivers and Windows updates already written to the transfer path and reports the space freed. Sending does
not mean the closed side has imported them. Pending packages, settings, history and transfer batches are not removed;
catalogs and incomplete or untracked downloads are also kept. The normal cache retains the newest configured number
of sent versions per component until you use this button.

After cleanup, resending a driver downloads it again; to resend a Windows update, search for its KB and download it
again. The cache defaults to `C:\ProgramData\DriverSync\online-cache` and can be moved under **Settings → Download
cache**. Do not run older copies of UpdateBridge or DriverSync while cleaning the cache.

### Stopping downloads

Use **Stop** on **Sync**, or **Stop download** on **Windows updates** or **Manual drivers**. Stopping may wait for
the current network request or file operation; a batch already being published can finish. Partial downloads remain
in the cache for a later retry.

---

## 🪟 Windows updates

### Manual KB search

Use the **Windows updates** tab to enter a KB number and search the Microsoft Update Catalog. Verify the title, product, architecture, build, and prerequisites before downloading.

The destination OS is a folder label only. UpdateBridge does **not** validate:

- Installed build or applicability
- Prerequisites
- ESU licensing or eligibility
- Whether a machine needs the update

### Automatic checks

Select the required operating system releases under **Automatic Windows updates**. Scheduled syncs search for the newest security-classified cumulative and separate servicing stack updates for the selected releases.

- Windows 10: 1809 through 22H2
- Windows 11: 21H2 through 25H2
- Windows Server: 2016, 2019, 2022, and 2025
- Preview, dynamic, .NET, and non-x64 results are excluded
- Microsoft may stop publishing updates for an edition or release
- Separate SSUs may not exist when they are combined with cumulative updates

> [!IMPORTANT]
> Catalog search depends on Microsoft website HTML and may require updates if Microsoft changes it.

---

## ⏰ Scheduling

### Internet-side sync

Under **Settings**, configure the days and hours in which automatic checks run. Configure the frequency inside that window, or use **0** for once per day.

Use **Run on a schedule even when closed…** to create a Windows scheduled task for the same schedule.

### Closed-network import

Under **Settings**, configure import and cleanup days and hours. Use **Import on a schedule even when closed…** to create the scheduled task.

The Windows task account needs read/write access to the inbox and repository locations it uses.

---

## 🔐 Integrity and security

UpdateBridge applies several independent protections:

| Check | Purpose |
|---|---|
| SHA-256 | Verifies package files and batch contents |
| Catalog digest | Verifies Microsoft package download digests when supplied |
| Vendor Authenticode | Checks supported Dell, HP, ASUS, and Lenovo package signatures |
| Shared batch key | Creates an HMAC manifest for transfer authentication |

Set the same **Shared batch key** on both sides to authenticate batches. The key must be kept secret and distributed securely outside UpdateBridge.

> [!WARNING]
> A batch SHA-256 detects unintended changes in transit, but it does not authenticate the sender. Use the shared batch key for HMAC authentication.

---

## 🧹 Sharing and cleanup

The closed-network **Share & clean up** view scans:

- Imported UpdateBridge packages
- Older component versions
- Loose driver files on the repository share
- Optional extra folders listed in Settings

Files that cannot be identified are never touched. Identified files can be moved to `_Removed\<date>` for review and are deleted after the configured retention period.

When **Clean up automatically after each import** is enabled, the newest component version is retained unless a version is pinned or in use.

> [!CAUTION]
> Automatic cleanup requires delete rights on the repository share. Review the cleanup preview before enabling it on a production share.

---

## ⚙️ Configuration

| Location | Purpose |
|---|---|
| `C:\ProgramData\DriverSync\online.json` | Internet-side settings (legacy path retained for compatibility) |
| `C:\ProgramData\DriverSync\offline.json` | Closed-network settings (legacy path retained for compatibility) |
| `C:\ProgramData\DriverSync\folder-rules.json` | Component folder mapping (legacy path retained for compatibility) |
| `C:\ProgramData\DriverSync\online-cache\` | Download cache and history (legacy path retained for compatibility) |
| `C:\ProgramData\DriverSync\logs\` | Application logs (legacy path retained for compatibility) |

---

## 💻 Command line

```text
UpdateBridge.exe sync [--no-export] [--config file]  One sync run
UpdateBridge.exe import [--config file]               One import run
UpdateBridge.exe cleanup [--apply] [--config file]    Preview or apply cleanup
UpdateBridge.exe refresh-models                      Refresh vendor model lists
UpdateBridge.exe offline                             Open closed-network mode
```

Exit code `1` indicates that an operation failed or a batch was rejected. Details are written to the log.

---

## 🧪 Development

### Run tests

Run from the `Original_Code` source folder:

```powershell
python -m pip install -r requirements.txt
python -m pytest -q tests
```

### Build on Windows

Requirements:

- Python 3.11 or newer
- Windows
- Required build dependencies from `requirements.txt`

From a Command Prompt in `Original_Code`, run:

```cmd
build\build_windows.bat
```

The script installs build dependencies, runs the tests, and creates:

- `Original_Code\dist\UpdateBridge-<version>-win64.zip` — application folder for manual use on either side.
- `Original_Code\dist\UpdateBridge-Closed-<version>.zip` — application and installer for the closed network.

The regular ZIP does not include `Online.cmd`, `Offline.cmd`, documentation, or `check_vendor_access.ps1`.
Use the executable with `online` or `offline` as shown above. The closed-network ZIP includes `Install.cmd`.
Review the Defender detection noted above before distributing either archive.

---

## 🗺️ Code layout

```text
Original_Code\driversync\
├── vendors/              Dell, HP, ASUS, Lenovo, and Microsoft catalog readers
├── online.py             Model matching and package downloads
├── fetch.py              HTTP resume and integrity checks
├── signature.py          Windows Authenticode checks
├── cab.py                CAB catalog extraction
├── transfer.py           Batch and manifest handling
├── repo.py               Import, versions, pins, and repository reports
├── groups.py             Component folder rules
├── share.py              Repository scan and cleanup
├── state.py              SQLite state for online mode
├── gui/                 PySide6 interfaces
├── schedule.py           Schedule and Windows task helpers
└── cli.py                Command-line operations

Original_Code\tests\                    Automated tests
Original_Code\build\build_windows.bat   Windows build script
Original_Code\check_vendor_access.ps1   Vendor connectivity check
```

---

## 📚 Documentation

- 📦 [Deployment guide](./DEPLOY.md)
- ⚡ [Quick start text](./README.txt)
- 🛠️ `Ready-Closed-1.5.1\Install.cmd`
- 🌐 `Ready-Online-1.5.1-updated\Online.cmd`
