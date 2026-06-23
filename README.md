# WSA_Ghostapp_cleaner
# WSA Ghost App Cleaner 👻

A unified, automated PowerShell utility designed to detect and surgically remove "ghost" applications from the Windows Subsystem for Android (WSA). 

When Android apps are uninstalled or corrupted halfway, they often leave lingering shortcuts in the Windows Start Menu, ghost listings in Windows Settings, and broken registry entries. This tool automates the multi-step manual process required to bridge the gap between Windows and Android architectures to fully purge them.

---

## 🚀 Features

* **Smart Connection Signal:** Active checking mechanism that verifies the Android Debug Bridge (ADB) connection status. If WSA is asleep or offline, the script safely halts to prevent false positive flags.
* **Automatic Cross-Reference Scan:** Dynamically matches live Android packages against native Windows Registry keys to instantly isolate broken entries without requiring manual package ID input.
* **Surgical Android Purge:** Cleans out deep-level package registrations via ADB commands.
* **Start Menu Cleanup:** Automatically locates and deletes orphaned shortcut links (`.lnk`) from both User and System paths.
* **Registry Correction:** Wipes the specific corrupted keys under `CurrentVersion\Uninstall` that cause apps to stay stuck in the Windows "Installed Apps" list.
* **Interface Memory Reset:** Flushes the `WsaClient.exe` process cache, forcing Windows to update its visual lists immediately.

---

## 🛠️ How It Works (The Logic)

The script bridges the cross-platform divide in four distinct stages:
[1. Handshake Check] ──> [2. Discovery Scan] ──> [3. Surgical Removal] ──> [4. Memory Flush]
(ADB Status)         (Registry vs Android)     (Reg/Shortcuts/ADB)       (WsaClient Reset)

1. **The Handshake:** Tests the ADB port (`127.0.0.1:58526`). If it doesn't see the active flag string `package:`, it gracefully safely terminates execution.
2. **The Cross-Reference:** Scans through `HKCU` and `HLKM` uninstall subkeys looking for strings calling `WsaClient.exe`. It verifies if that package identifier exists inside the active Android partition.
3. **The Purge Loop:** Feeds isolated targets into a programmatic object array to clear files, registry entries, and shortcuts concurrently.

---

## 📦 Getting Started

### Prerequisites
* Windows 11 with **Windows Subsystem for Android (WSA)** installed.
* **Developer Mode** toggled ON inside your WSA Settings panel.
* **ADB (Android Debug Bridge)** configured and accessible in your system's environment variables.

### Installation & Execution
1. Clone this repository or download the `WSA-AutoCleaner.ps1` file:
   ```bash
   git clone [https://github.com/yourusername/wsa-ghost-cleaner.git](https://github.com/yourusername/wsa-ghost-cleaner.git)

   Navigate to the script directory, right-click WSA-AutoCleaner.ps1, and select Run with PowerShell.

💡 Note on Execution Policies: If Windows restricts running scripts on your machine, you can bypass the execution policy safely through your terminal by running:
powershell -ExecutionPolicy Bypass -File "path\to\WSA-AutoCleaner.ps1"

📜 Code Overview
The script is built purely in native PowerShell, utilizing structured object arrays to pass parameters dynamically:

PowerShell
# Cross-reference tracking logic engine snippet
if ($activePackages -notcontains $registryPackageName) {
    $ghostApps += [PSCustomObject]@{
        AppName     = $displayName
        PackageName = $registryPackageName
        RegPath     = $_.PSPath
    }
}
🤝 Contributing
Contributions, issues, and feature requests are welcome! Feel free to check the issues page if you want to expand the tool's capabilities (such as adding a GUI interface).

📄 License
This project is licensed under the MIT License. Feel free to modify and share it.
