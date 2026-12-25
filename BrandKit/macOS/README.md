# Brand Kit Importer for Mac

For macOS 13.5 or later, with Apple silicon (M1 or later) or an Intel processor. [Back to the main page](../README.md)

## Install it

1. Open **Terminal**: press Command and Space, type `Terminal` and press Return.
2. Copy this line, paste it into Terminal and press Return:

   ```sh
   /bin/bash -c "$(curl -fsSL --retry 3 https://raw.githubusercontent.com/alexusa75/Copilot/master/BrandKit/macOS/install.sh)"
   ```

3. Read what will be installed, type `y` and press Return. When it is done, it offers to start the app.

You do not need administrator rights. The line downloads and runs [install.sh](install.sh), which you can read here first. Installing from Terminal also avoids the messages macOS shows for apps that were downloaded with a web browser.

### What the installer shows you

This is the list on a Mac with Apple silicon that already has Google Chrome:

```text
  Brand Kit Importer 0.2.3 setup
  This Mac: macOS 26.7, Apple silicon
  A community tool, provided as is. It is not a Microsoft product.

  WHAT WILL BE INSTALLED
  1. Brand Kit Importer 0.2.3 for Mac (Apple silicon)
       What it does   Imports images and icons from SharePoint into a Microsoft 365 Copilot Brand Kit
       Download       48 MB from GitHub (alexusa75/Copilot), checked with SHA-256
       Folder         /Users/you/Applications/Brand Kit Importer (161 MB)
       It includes these, which stay in its folder and change nothing else on this Mac:
         - Node.js 26.15.1 (Node.js project, MIT license): runs the app
         - playwright-core 1.65.2 (Microsoft, Apache 2.0 license): opens the Microsoft sign-in window
         - zod 4.6.7 (open source, MIT license): checks data
  2. The app icon "Brand Kit Importer" in the same Applications folder, which starts it

  ALREADY ON THIS MAC
  Google Chrome, used for the Microsoft sign-in window. Nothing to install.

  NOT NEEDED
  Administrator rights, Node.js, GitHub Copilot or a GitHub account.
```

If the Mac has neither Google Chrome nor Microsoft Edge, the list also has Google Chrome, which it installs from Google.

## Start it

Press Command and Space, type `Brand Kit Importer` and press Return. You can also open **Brand Kit Importer** in the **Applications** folder of your home folder. A Terminal window opens, and then the page opens in your web browser. Keep the Terminal window open while you work. When you are done, select **Quit** on the page.

## Where everything is

| What | Where |
|---|---|
| The app and its icon | `~/Applications` (the Applications folder in your home folder) |
| Your sign-in, settings and import records | `~/Library/Application Support/BrandKitImporter` |

To open one of these folders in Finder, select **Go** > **Go to Folder**, paste the address and press Return.

## Remove it

1. Select **Quit** on the page.
2. Open `~/Applications` and move **Brand Kit Importer** (the folder and the app icon) to the Trash.
3. To also remove your sign-in, settings and import records, open `~/Library/Application Support` and move the **BrandKitImporter** folder to the Trash.

## For IT

- To install without questions, for the user who runs it:

  ```sh
  curl -fsSLO --retry 3 https://raw.githubusercontent.com/alexusa75/Copilot/master/BrandKit/macOS/install.sh
  /bin/bash install.sh --yes
  ```

  It returns 0 when the app is installed and ready, 2 when it stopped, and 3 when the app is installed but its check found a problem.
- On Macs that cannot download from GitHub, put `brandkit-importer-0.2.3-macos-arm64.tar.gz` or `brandkit-importer-0.2.3-macos-x64.tar.gz` in the same folder as `install.sh`. It uses that file, after checking it, instead of downloading.
- The [admin and security page](../docs/admin-security.md) covers code signing, proxies, network addresses and settings.
