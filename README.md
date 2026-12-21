# 🔄 UpdateBridge 1.4.0

<div align="center">

**Stage Dell, HP, and Microsoft Windows updates for a closed or air-gapped network.**

[![Platform](https://img.shields.io/badge/platform-Windows-0078D4?logo=windows&logoColor=white)](https://www.microsoft.com/windows)
[![UI](https://img.shields.io/badge/UI-PySide6-41CD52?logo=qt&logoColor=white)](https://wiki.qt.io/Qt_for_Python)
[![Version](https://img.shields.io/badge/version-1.4.0-blue)](./DEPLOY.md)

</div>

---

## ✨ What UpdateBridge does

UpdateBridge bridges the gap between vendor update catalogs and machines that cannot access the internet:

- 🖥️ Downloads Dell BIOS, firmware, and drivers
- 🖨️ Downloads HP BIOS, firmware, and SoftPaq packages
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
| 🌐 Internet | `Online.cmd` or `UpdateBridge.exe online` | Select models, check catalogs, download updates, and build batches |
| 🔒 Closed network | `Offline.cmd` or `UpdateBridge.exe offline` | Import, verify, organize, browse, pin, and clean up packages |

---

## 📥 Quick start

### 1. Extract the package

Extract the complete ZIP archive, keeping `UpdateBridge.exe` together with its `_internal` directory.

```text
UpdateBridge\
├── UpdateBridge.exe
└── _internal\
```

### 2. Prepare the internet-side PC

From the unzipped setup folder, run:

```powershell
powershell -ExecutionPolicy Bypass -File .\check_vendor_access.ps1
```

Allow access to the required hosts through the firewall or web proxy:

| Vendor | Hosts |
|---|---|
| Dell | `downloads.dell.com` |
| HP | `hpia.hpcloud.hp.com`, `ftp.hp.com` |
| Microsoft | `www.catalog.update.microsoft.com`, `*.download.windowsupdate.com` |

Add `-Proxy http://proxy:8080` to the vendor-access check if Windows proxy settings are not picked up automatically.

### 3. Run online mode

1. Start `Online.cmd`.
2. Open **Models** and select Dell or HP hardware.
3. Choose the package types and Windows versions to download.
4. Set the **Transfer path** under **Settings**.
5. Use **Check for updates now** for an immediate run.

> [!TIP]
> Use **Build batches in** to stage completed batches before publishing them to the watched transfer folder.

### 4. Transfer and import

Transfer complete batch folders, including `manifest.json` and any `manifest.json.hmac` file.

On the closed-network PC:

1. Start `Offline.cmd`.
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
| Microsoft | Windows 10, Windows 11, and Windows Server | Microsoft Update Catalog |

The model picker is populated from Dell and HP catalogs. New models do not need to be added to a hard-coded list. A model not listed by a catalog can also be entered manually.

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
| Dell/HP Authenticode | Checks vendor package signatures where supported |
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
UpdateBridge.exe refresh-models                      Refresh Dell and HP model lists
UpdateBridge.exe offline                             Open closed-network mode
```

Exit code `1` indicates that an operation failed or a batch was rejected. Details are written to the log.

---

## 🧪 Development

### Run tests

```powershell
python -m pip install -r requirements.txt
python -m pytest -q tests
```

### Build on Windows

Requirements:

- Python 3.11 or newer
- Windows
- Required build dependencies from `requirements.txt`

```bat
build\build_windows.bat
```

The build runs tests and creates `dist\UpdateBridge\UpdateBridge.exe` plus `dist\UpdateBridge-<version>-win64.zip`.

---

## 🗺️ Code layout

```text
updatebridge/
├── vendors/dell.py       Dell catalog reader
├── vendors/hp.py         HP catalog reader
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

tests/                    Automated tests
build/build_windows.bat   Windows build script
check_vendor_access.ps1   Vendor connectivity check
```

---

## 📚 Documentation

- 📦 [Deployment guide](./DEPLOY.md)
- ⚡ [Quick start text](./README.txt)
- 🛠️ [Offline launch](./Offline.cmd)
- 🌐 [Online launch](./Online.cmd)
