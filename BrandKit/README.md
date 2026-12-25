# Brand Kit Importer

Brand Kit Importer copies the images and icons you keep in SharePoint into a Microsoft 365 Copilot **Brand Kit**, with your own tags and descriptions.

It is a small app that runs on your own computer and opens in your web browser. It works on **Windows, Mac and Linux**. You do not need GitHub Copilot, a GitHub account or any programming tools.

![A finished import: each file with its name, tags and description in the Brand Kit](docs/images/import-finished.png)

[Install it](#install-it) | [What gets installed](#what-gets-installed) | [Before you start](#before-you-start) | [Use it](#use-it) | [Download by hand](#download-by-hand) | [Update or remove it](#update-or-remove-it) | [Help](#help)

## Install it

Use the installer for your computer. It finds the right version, shows you everything it will install, and asks before it changes anything.

| Your computer | Go to |
|---|---|
| **Windows** 10 or 11, with any processor: Intel, AMD or Arm | [Windows](#windows) |
| **Mac** with macOS 13.5 or later, with Apple silicon or Intel | [Mac](#mac) |
| **Linux**, x64 or Arm64 | [Linux](#linux) |

### Windows

1. **[Download the Windows installer](https://github.com/alexusa75/Copilot/releases/download/brandkit-importer-v0.2.3/BrandKitImporter-Windows-Setup.zip)**.
2. Right-click the downloaded .zip file, select **Extract All**, then **Extract**.
3. In the folder that opens, double-click **Install Brand Kit Importer**. If Windows shows a warning, select **Run**, or **More info** and then **Run anyway**.
4. Read what will be installed, type `Y` and press Enter.

From then on, start **Brand Kit Importer** from the Start menu or the desktop. See [Windows in detail](Windows/README.md).

### Mac

1. Open **Terminal**: press Command and Space, type `Terminal` and press Return.
2. Copy this line, paste it into Terminal and press Return:

   ```sh
   /bin/bash -c "$(curl -fsSL --retry 3 https://raw.githubusercontent.com/alexusa75/Copilot/master/BrandKit/macOS/install.sh)"
   ```

3. Read what will be installed, type `y` and press Return.

From then on, start **Brand Kit Importer** with Spotlight: press Command and Space, and type its name. See [Mac in detail](macOS/README.md).

### Linux

1. Open a terminal, paste this line and press Enter:

   ```sh
   bash -c "$(curl -fsSL --retry 3 https://raw.githubusercontent.com/alexusa75/Copilot/master/BrandKit/Linux/install.sh)"
   ```

2. Read what will be installed, type `y` and press Enter. It asks for your password only if a system package is missing.

From then on, start **Brand Kit Importer** from the applications menu. See [Linux in detail](Linux/README.md).

## What gets installed

Version 0.2.3 installs this. The installer shows the same list before it starts.

| What | Why | When |
|---|---|---|
| **Brand Kit Importer** 0.2.3 | The app itself | Always |
| **Node.js** 26.15.1 (by the Node.js project, MIT license) | Runs the app | Always, inside the app's folder |
| **playwright-core** 1.65.2 (by Microsoft, Apache 2.0 license) | Opens the Microsoft sign-in window | Always, inside the app's folder |
| **zod** 4.6.7 (open source, MIT license) | Checks data | Always, inside the app's folder |
| **Shortcuts** | Start the app | Always |
| **Microsoft Edge** (Windows) or **Google Chrome** (Mac and Linux) | Shows the Microsoft sign-in window | Only if your computer has neither of them |
| **libatomic**, a small system library | Needed by Node.js | Only on Linux, if it is missing |

- **Where:** in your own user folder. The download is 39 to 54 MB, and it takes 104 to 166 MB on disk.
- **Your computer stays as it is:** the Node.js in the app's folder does not affect any other program. There are no services, no startup programs and no usage tracking.
- **Administrator rights:** not needed for the app. Windows or Linux can ask for them only to add a missing browser or library.

## Before you start

You need:

- **A work account with Microsoft 365 Copilot** that can open [Brand Kit](https://copilot.cloud.microsoft/create/brandkit).
- **A Personal Brand Kit** that you can edit. Create one in Brand Kit if you do not have one yet.
- **A SharePoint folder** with your images, your icons, or one for each, in the same organization. It needs:
  - a column with the **tags** of each file. Put several tags in it separated by commas, for example `Blue, Product, Spring`;
  - if you want, a column with the **description** of each file.

| Folder | File types | Largest file |
|---|---|---|
| Images | PNG, JPEG, SVG | 50 MB |
| Icons | PNG, SVG | 50 MB (SVG: 10 MB) |

## Use it

1. **Start Brand Kit Importer.** A small window opens, and then its page opens in your web browser. Keep the small window open while you work.
2. **Connect.** Enter your work account, select **Connect**, and sign in when the Microsoft sign-in window opens.
3. **Choose your Brand Kit.**
4. **Point to your SharePoint folders.** Paste the address of each folder from your browser, and enter the name of the tags column and, if you have one, of the description column.
5. **Choose what happens to the tags and description Copilot writes** for each file: **Add mine to Copilot's** keeps both, and **Use only mine** removes Copilot's.
6. **Select Validate all**, then **Preview import**, to check everything first. Nothing is imported yet.
7. **Select Import to Brand Kit**, look at the plan and confirm. Try **Only the first** few files the first time.
8. **Select Quit** when you are done.

<img src="docs/images/brand-kit-importer.png" width="620" alt="The Brand Kit Importer page, with the connection, the Brand Kit, and the SharePoint folders of images and icons">

**Preview import** shows what will happen to each file:

![The import preview: each file with its name, tags, description and result](docs/images/preview.png)

**How long does it take?** Plan a few minutes for each import. After the files are uploaded, the app waits for Copilot to write its own tags and description for each one (up to 2 minutes for every 20 files), and then refreshes the Brand Kit index. In our test, 9 icons took a little over 2 minutes.

The [customer guide](docs/customer-guide.md) explains every step and option.

## Download by hand

Use this if the installer cannot run on your computer, for example because your organization blocks scripts. Each file has everything the app needs, except the last one.

| Your computer | Download |
|---|---|
| **Windows** with an Intel or AMD processor (most PCs) | [brandkit-importer-0.2.3-windows-x64.zip](https://github.com/alexusa75/Copilot/releases/download/brandkit-importer-v0.2.3/brandkit-importer-0.2.3-windows-x64.zip) (43 MB) |
| **Windows** with an Arm processor (for example Snapdragon) | [brandkit-importer-0.2.3-windows-arm64.zip](https://github.com/alexusa75/Copilot/releases/download/brandkit-importer-v0.2.3/brandkit-importer-0.2.3-windows-arm64.zip) (39 MB) |
| **Mac** with Apple silicon (M1 or later) | [brandkit-importer-0.2.3-macos-arm64.tar.gz](https://github.com/alexusa75/Copilot/releases/download/brandkit-importer-v0.2.3/brandkit-importer-0.2.3-macos-arm64.tar.gz) (48 MB) |
| **Mac** with an Intel processor | [brandkit-importer-0.2.3-macos-x64.tar.gz](https://github.com/alexusa75/Copilot/releases/download/brandkit-importer-v0.2.3/brandkit-importer-0.2.3-macos-x64.tar.gz) (49 MB) |
| **Linux** x64 | [brandkit-importer-0.2.3-linux-x64.tar.gz](https://github.com/alexusa75/Copilot/releases/download/brandkit-importer-v0.2.3/brandkit-importer-0.2.3-linux-x64.tar.gz) (54 MB) |
| **Linux** Arm64 | [brandkit-importer-0.2.3-linux-arm64.tar.gz](https://github.com/alexusa75/Copilot/releases/download/brandkit-importer-v0.2.3/brandkit-importer-0.2.3-linux-arm64.tar.gz) (53 MB) |
| Any computer that **already has Node.js** 22.15 or later | [brandkit-importer-0.2.3-any-os-with-nodejs.zip](https://github.com/alexusa75/Copilot/releases/download/brandkit-importer-v0.2.3/brandkit-importer-0.2.3-any-os-with-nodejs.zip) (4.8 MB) |

**Not sure which one?**

- **Windows:** open **Settings** > **System** > **About** and look at **System type**. It says "x64-based processor" (Intel or AMD) or "ARM-based processor".
- **Mac:** open the Apple menu > **About This Mac**. "Chip Apple M..." means Apple silicon; "Processor ... Intel" means Intel.
- **Linux:** run `uname -m`. `x86_64` means x64; `aarch64` means Arm64.

Then follow [how to start it](docs/customer-guide.md#start-brand-kit-importer) in the customer guide. You also need Microsoft Edge or Google Chrome on the computer. To check a download, compare it with [SHA256SUMS.txt](https://github.com/alexusa75/Copilot/releases/download/brandkit-importer-v0.2.3/SHA256SUMS.txt) as [the guide explains](docs/customer-guide.md#check-the-download).

## Update or remove it

- **Update:** come back to this page and run the installer again. It replaces the app and keeps your sign-in, settings and import records.
- **Remove:** quit the app and delete its folder and shortcuts. The exact places are on the [Windows](Windows/README.md#remove-it), [Mac](macOS/README.md#remove-it) and [Linux](Linux/README.md#remove-it) pages. Files you already imported stay in Brand Kit.

## Help

| What you see | What to do |
|---|---|
| The installer says that the download did not work | Your network may block it. [Download by hand](#download-by-hand) in your browser instead, or ask IT to allow `github.com` and `githubusercontent.com`. |
| Terminal shows an error that starts with `curl:` | GitHub or your network had a problem. Wait a minute and run the line again. If it keeps failing, [download by hand](#download-by-hand). |
| Your organization blocks the installer or the app | Show IT the [admin and security page](docs/admin-security.md). It explains what the app does and what to allow. |
| "The sign-in was not finished in time" | Select **Connect** again, sign in when the window opens, and wait until Brand Kit loads. You have 5 minutes. |
| A column is not found | Select one of the names under **Did you mean**, or open **Show all available columns**. |
| Some files are skipped | The plan shows the reason for each one: for example, Brand Kit does not accept WebP files or JPEG icons, or the file is already in the kit. |
| Your tags or descriptions do not show in Brand Kit | Select **Finish waiting files**, then **Refresh the Brand Kit index**, and reload Brand Kit. |

More answers are in the [customer guide](docs/customer-guide.md#troubleshooting). If you are still stuck, ask the person who shared this page with you.

## Good to know

- **For IT and security teams:** the [admin and security page](docs/admin-security.md) lists what runs, what it connects to, what it stores and how to control it.
- **Your data stays with you:** the app runs on your computer, signs in through Microsoft's own pages, and talks only to Microsoft 365. It reads your SharePoint folders and changes only the Brand Kit you choose, after you confirm.
- This is a community tool, not a Microsoft product, and it is provided as is. It uses the same private web services as the Brand Kit web app, which Microsoft can change without notice.
