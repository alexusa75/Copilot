# Brand Kit Importer for Windows

For Windows 10 and 11 (64-bit), with an Intel, AMD or Arm processor. [Back to the main page](../README.md)

## Install it

1. **[Download the Windows installer](https://github.com/alexusa75/Copilot/releases/download/brandkit-importer-v0.3.0/BrandKitImporter-Windows-Setup.zip)**. The same file works on every Windows computer.
2. Right-click the downloaded .zip file, select **Extract All**, then **Extract**.
3. In the folder that opens, double-click **Install Brand Kit Importer**.
4. Read what will be installed, type `Y` and press Enter. When it is done, it offers to start the app.

You do not need administrator rights.

### If Windows shows a warning

The installer has no publisher certificate, so Windows can ask before it runs it:

- **Open File - Security Warning:** select **Run**.
- **Windows protected your PC:** select **More info**, then **Run anyway**.

To avoid the warning, do this before step 2: right-click the .zip file, select **Properties**, check **Unblock** at the bottom, and select **OK**.

### What the installer shows you

This is the list on a computer with an Intel or AMD processor that already has Microsoft Edge:

```text
  Brand Kit Importer 0.3.0 setup
  This computer: Windows 11 Enterprise, Intel or AMD processor
  A community tool, provided as is. It is not a Microsoft product.

  WHAT WILL BE INSTALLED
  1. Brand Kit Importer 0.3.0 for Windows (Intel or AMD)
       What it does   Imports images and icons from SharePoint into a Microsoft 365 Copilot Brand Kit
       Download       43 MB from GitHub (alexusa75/Copilot), checked with SHA-256
       Folder         C:\Users\you\AppData\Local\Programs\Brand Kit Importer (116 MB)
       It includes these, which stay in its folder and change nothing else on this computer:
         - Node.js 26.15.1 (Node.js project, MIT license): runs the app
         - playwright-core 1.65.2 (Microsoft, Apache 2.0 license): opens the Microsoft sign-in window
         - zod 4.6.7 (open source, MIT license): checks data
  2. Shortcuts to Brand Kit Importer in the Start menu and on the desktop

  ALREADY ON THIS COMPUTER
  Microsoft Edge, used for the Microsoft sign-in window. Nothing to install.

  NOT NEEDED
  Administrator rights, Node.js, GitHub Copilot or a GitHub account.
```

If the computer has neither Microsoft Edge nor Google Chrome, the list also has Microsoft Edge, which it installs from Microsoft with winget, the Windows package manager.

## Update it

1. In the app, select **Quit** at the top right of the page, and close the browser tab. The version you have is next to that button.
2. **[Download the new Windows installer](https://github.com/alexusa75/Copilot/releases/download/brandkit-importer-v0.3.0/BrandKitImporter-Windows-Setup.zip)** and extract it, as in steps 1 and 2 above. An installer you downloaded before installs its own, older version.
3. Double-click **Install Brand Kit Importer** in the new folder. Under **ALREADY ON THIS COMPUTER**, it shows the version it will replace. Type `Y` and press Enter.
4. Start **Brand Kit Importer** as usual. The top right of the page now shows **v0.3.0**.

Your sign-in, settings and import records are kept. If an import had stopped in version 0.2, [finish it like this](../README.md#finish-an-import-that-stopped-in-version-02).

## Start it

Select **Brand Kit Importer** in the Start menu or on the desktop. A small window opens, and then the page opens in your web browser. Keep the small window open while you work. When you are done, select **Quit** on the page.

## Where everything is

| What | Where |
|---|---|
| The app | `%LOCALAPPDATA%\Programs\Brand Kit Importer` |
| Shortcuts | The Start menu and the desktop |
| Your sign-in, settings and import records | `%LOCALAPPDATA%\BrandKitImporter` |

To open one of these folders, press the Windows key and R, paste the address and press Enter.

## Remove it

1. Select **Quit** on the page.
2. Open `%LOCALAPPDATA%\Programs` and delete the **Brand Kit Importer** folder.
3. Delete the **Brand Kit Importer** shortcut on the desktop. For the one in the Start menu, open `%APPDATA%\Microsoft\Windows\Start Menu\Programs` and delete it there.
4. To also remove your sign-in, settings and import records, open `%LOCALAPPDATA%` and delete the **BrandKitImporter** folder.

## For IT

- [Install Brand Kit Importer.cmd](Install%20Brand%20Kit%20Importer.cmd) only starts [setup-files\Install-BrandKitImporter.ps1](setup-files/Install-BrandKitImporter.ps1), which you can read here before anyone runs it. The download holds the same two files.
- To install without questions, for the user who runs it:

  ```powershell
  powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\setup-files\Install-BrandKitImporter.ps1 -Yes
  ```

  The same command updates an earlier version; the app must not be running. `-InstallDir <folder>` installs somewhere else and `-NoShortcuts` adds no shortcuts. It returns 0 when the app is installed and ready, 2 when it stopped, and 3 when the app is installed but its check found a problem.
- On computers that cannot download from GitHub, put `brandkit-importer-0.3.0-windows-x64.zip` or `brandkit-importer-0.3.0-windows-arm64.zip` next to **Install Brand Kit Importer**. It uses that file, after checking it, instead of downloading.
- The [admin and security page](../docs/admin-security.md) covers application control, proxies, network addresses and settings.
