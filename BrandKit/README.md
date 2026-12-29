# Brand Kit Importer

Brand Kit Importer copies the images and icons you keep in SharePoint into a Microsoft 365 Copilot **Brand Kit**, with your own tags and descriptions.

It is a small app that runs on your own computer and opens in your web browser. It works on **Windows, Mac and Linux**. You do not need GitHub Copilot, a GitHub account or any programming tools.

> **Do you already have it?** The newest version is **0.3.0**. See [Update to a new version](#update-to-a-new-version). The update keeps your sign-in and settings, and the new version can finish an import that stopped.

![A finished import: each file with its name, tags and description in the Brand Kit](docs/images/import-finished.png)

[Install it](#install-it) | [Update to a new version](#update-to-a-new-version) | [What gets installed](#what-gets-installed) | [Before you start](#before-you-start) | [Use it](#use-it) | [Batches](#batches) | [If an import stops](#if-an-import-stops) | [What each button does](#what-each-button-does) | [Download by hand](#download-by-hand) | [Remove it](#remove-it) | [Help](#help)

## Install it

Use the installer for your computer. It finds the right version, shows you everything it will install, and asks before it changes anything.

| Your computer | Go to |
|---|---|
| **Windows** 10 or 11, with any processor: Intel, AMD or Arm | [Windows](#windows) |
| **Mac** with macOS 13.5 or later, with Apple silicon or Intel | [Mac](#mac) |
| **Linux**, x64 or Arm64 | [Linux](#linux) |

### Windows

1. **[Download the Windows installer](https://github.com/alexusa75/Copilot/releases/download/brandkit-importer-v0.3.0/BrandKitImporter-Windows-Setup.zip)**.
2. Right-click the downloaded .zip file, select **Extract All**, then **Extract**.
3. In the folder that opens, double-click **Install Brand Kit Importer**. If Windows shows a warning, select **Run**, or **More info** and then **Run anyway**.
4. Read what will be installed, type `Y` and press Enter.

From then on, start **Brand Kit Importer** from the Start menu or the desktop. See [Windows in detail](Windows/README.md).

### Mac

1. Open **Terminal**: press Command and Space, type `Terminal` and press Return.
2. Copy this line, paste it into Terminal and press Return:

   ```sh
   curl -fsSL --retry 3 -o ~/brandkit-setup.sh https://raw.githubusercontent.com/alexusa75/Copilot/master/BrandKit/macOS/install.sh && bash ~/brandkit-setup.sh
   ```

3. Read what will be installed, type `y` and press Return.

From then on, start **Brand Kit Importer** with Spotlight: press Command and Space, and type its name. See [Mac in detail](macOS/README.md).

### Linux

1. Open a terminal, paste this line and press Enter:

   ```sh
   curl -fsSL --retry 3 -o ~/brandkit-setup.sh https://raw.githubusercontent.com/alexusa75/Copilot/master/BrandKit/Linux/install.sh && bash ~/brandkit-setup.sh
   ```

2. Read what will be installed, type `y` and press Enter. It asks for your password only if a system package is missing.

From then on, start **Brand Kit Importer** from the applications menu. See [Linux in detail](Linux/README.md).

## Update to a new version

Your sign-in, settings and import records are kept.

1. **See which version you have.** It is at the top right of the app's page, for example `v0.2.3`. The newest version is **0.3.0**.
2. **Close the app:** select **Quit** at the top right of its page, then close the browser tab. If an import is running, let it finish or pause it first.
3. **Install the new version over the old one:**

   | How you installed it | What to do now |
   |---|---|
   | **Windows**, with the installer | **[Download the new Windows installer](https://github.com/alexusa75/Copilot/releases/download/brandkit-importer-v0.3.0/BrandKitImporter-Windows-Setup.zip)**, extract it and double-click **Install Brand Kit Importer**. Do not use the installer you downloaded before: it installs the old version again. |
   | **Mac**, in Terminal | Run [the line for Mac](#mac) on this page. |
   | **Linux**, in a terminal | Run [the line for Linux](#linux) on this page. |
   | **By hand**, from a folder you extracted | [Download the new file](#download-by-hand) for your computer, extract it to a new folder and start it from there. When it works, delete the old folder. |

4. **Answer the installer.** It shows the version it found, for example "Brand Kit Importer 0.2.3. It will be replaced; your sign-in, settings and import records are kept." Type `y` to go on.
5. **Start Brand Kit Importer** as usual. The top right of the page now shows **v0.3.0**.

### Finish an import that stopped in version 0.2

When an import stopped in version 0.2, some files could stay in the Brand Kit without your tags or description. After the update:

1. Select **Connect** and choose the same Brand Kit. The page then says how many files were left half done.
2. Select **Finish these files**. The app writes the missing tags and descriptions and checks them.
3. Select **Import to Brand Kit...** to import the files that were not started. Files that are already in the kit are skipped.

### What is new in 0.3.0

- **One problem file no longer stops the import.** The app goes on with the other files and lists the problem at the end.
- **Long lists of tags work.** Brand Kit keeps 255 characters of tags for each file. The app now writes the tags that fit and tells you which ones it left out. In version 0.2, such a file stopped the import with "The saved metadata does not match the intended tags".
- **Batches.** Choose how many images and icons go in each batch, and whether the app runs them all or waits for you after each one.
- **Pause and resume.** Every step is saved, so you can continue at any time without repeating anything, even after closing the app.
- **Start from scratch.** Clear the saved progress whenever you want to begin again.
- **Update files that are already in the kit.** Choose whether their tags and description are left alone or replaced with the ones in SharePoint.

## What gets installed

Version 0.3.0 installs this. The installer shows the same list before it starts.

| What | Why | When |
|---|---|---|
| **Brand Kit Importer** 0.3.0 | The app itself | Always |
| **Node.js** 26.15.1 (by the Node.js project, MIT license) | Runs the app | Always, inside the app's folder |
| **playwright-core** 1.65.2 (by Microsoft, Apache 2.0 license) | Opens the Microsoft sign-in window | Always, inside the app's folder |
| **zod** 4.6.7 (open source, MIT license) | Checks data | Always, inside the app's folder |
| **Shortcuts** | Start the app | Always |
| **Microsoft Edge** (Windows) or **Google Chrome** (Mac and Linux) | Shows the Microsoft sign-in window | Only if your computer has neither of them |
| **libatomic**, a small system library | Needed by Node.js | Only on Linux, if it is missing |

- **Where:** in your own user folder. The download is 39 to 54 MB, and it takes 104 to 167 MB on disk.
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

Brand Kit keeps **255 characters of tags** and **255 characters of description** for each file. If there is more, the app keeps the first tags that fit, shortens the description at a word, and tells you.

## Use it

1. **Start Brand Kit Importer.** A small window opens, and then its page opens in your web browser. Keep the small window open while you work.
2. **Connect.** Enter your work account, select **Connect**, and sign in when the Microsoft sign-in window opens.
3. **Choose your Brand Kit.**
4. **Point to your SharePoint folders.** Paste the address of each folder from your browser, and enter the name of the tags column and, if you have one, of the description column.
5. **Make two choices for each folder:**
   - **The tags and description Copilot writes** for each file: **Add mine to Copilot's** keeps both, and **Use only mine** removes Copilot's.
   - **Files that are already in the Brand Kit:** **Skip them** leaves them as they are, and **Update their tags and description** replaces those with the ones in SharePoint. The pictures never change, and an empty field in SharePoint never erases a text of yours.
6. **Set the batches:** how many images and icons go in each one, and whether the app pauses after each batch. See [Batches](#batches).
7. **Select Validate all**, then **Preview import**, to check everything first. Nothing is imported yet.
8. **Select Import to Brand Kit**, look at the plan and confirm. Try **Only the first** few files the first time.
9. **Select Quit** when you are done.

<img src="docs/images/brand-kit-importer.png" width="620" alt="The Brand Kit Importer page, with the connection, the Brand Kit, the SharePoint folders of images and icons, and the batches">

**Preview import** shows what will happen to each file:

![The import preview: each file with what happens to it, its name, its tags and its description](docs/images/preview.png)

**How long does it take?** In our test, 200 icons took about 20 minutes, so plan about 6 seconds for each file: 10 minutes for 100 files, and 50 minutes for 500. Brand Kit takes most of that time, because it accepts only one change at a time. Keep the computer on and the app open. You can use the computer for other things meanwhile.

The [customer guide](docs/customer-guide.md) explains every step and option.

## Batches

The app imports a batch of files at a time. Choose the size for images and for icons, from 1 to 500 (it starts at 50), and what happens **when a batch finishes**:

- **Go on with the next batch:** the app runs every batch, one after the other, until all files are imported.
- **Pause until I select Continue:** the app stops after each batch, so you can check it in Brand Kit first. Then:
  1. Open the kit in Brand Kit and reload the page. The files of the batch are complete, with their tags and descriptions.
  2. Back in the app, select the green button, for example **Continue with batch 2 of 4**.
  3. Or select **Run the remaining batches without pausing**, or quit and continue another day.

![An import that waits after a batch: the green button continues with the next one](docs/images/batch-paused.png)

You can change your mind while an import runs, with **Pause after each batch**.

## If an import stops

The app saves every step on your computer. When you resume, it checks what is already in the Brand Kit and goes on from there. Nothing is imported or written twice.

| What happened | What the app does | What you do |
|---|---|---|
| One or more files have a problem, for example an SVG that Brand Kit refuses | It goes on with the other files and lists the problems with the reason | If you correct the files in SharePoint, select **Import to Brand Kit...** again: it reads the folder anew and skips what is done. If the problem was only temporary, select **Try these files again** |
| Brand Kit or your internet connection stops answering | It tries again several times, then pauses | Select **Resume import** when it works again |
| Your sign-in expired | It pauses | Select **Sign in and resume** |
| You selected **Pause** | It finishes the files that are already in the kit, then pauses. **Pause now** stops at once | Select **Resume import** |
| The app was closed, or the computer restarted | It keeps the progress | Start the app. The page says that an import is not finished: select **Show it**, then **Resume import** |

**To start from scratch**, select **Clear progress and start over...**. The app forgets that import; the files that are already in the Brand Kit stay there. When you import again, choose for each folder whether those files are skipped or updated.

## What each button does

The buttons are listed in the order you use them. Only the ones marked **Yes** can change your Brand Kit, and an import always asks you to confirm its plan first. Nothing ever changes in SharePoint.

| Button | What it does | Changes your Brand Kit? |
|---|---|---|
| **Connect** | Signs in with the work account you entered and lists your Personal Brand Kits. The first time, a Microsoft sign-in window opens: sign in there. | No |
| **Sign out and sign in as ...** | Appears only when this computer is signed in to Brand Kit with another account or organization. It removes the app's saved sign-in, then opens a sign-in window for the account you entered. Your settings and import records are kept. | No |
| **Validate all** | Checks everything and tells you what to fix: your sign-in, that you can edit the Brand Kit, each SharePoint folder, the supported files, the tags and description columns, and your choices. If a column name is wrong, select one of the names it suggests. A sign-in window can open for SharePoint. | No |
| **Preview import (dry run)** | Lists every file with what will happen to it: import, update, finish or skip, with its name in Brand Kit, its tags and its description. For a file that will be updated, it also shows what the file has now. Nothing is uploaded. | No |
| **Save configuration** | Saves what you entered on the page, on your computer, so it is filled in the next time you start the app. | No |
| **Import to Brand Kit...** | Checks everything again and shows the import plan. Choose **All files**, or only the first few files as a test. The import starts only when you select the green button under the plan and confirm. **Cancel** closes the plan. [More](#what-happens-during-an-import) | Yes, after you confirm |
| **Pause**, then **Pause now** | Pauses the import that is running. [More](#if-an-import-stops) | No |
| **Continue with batch ...** | Imports the next batch, after a pause between batches. [More](#batches) | Yes |
| **Run the remaining batches without pausing** | Imports all the batches that are left. | Yes |
| **Resume import**, **Sign in and resume** | Goes on with an import that was paused or stopped. [More](#if-an-import-stops) | Yes |
| **Try these files again** | Tries only the files that failed again, as they were when the import was planned. | Yes |
| **Finish these files** | Completes the files that an import in version 0.2 left half done. [More](#finish-an-import-that-stopped-in-version-02) | Yes |
| **Clear progress and start over...** | Forgets the saved progress of the import into this Brand Kit, so you can start from scratch. It asks you to confirm. | No |
| **Refresh the Brand Kit index** | Makes Brand Kit's **Edit details** show the current tags and descriptions, if it still shows old ones. [More](#refresh-the-brand-kit-index) | Only a temporary image, after you confirm |
| **Get updates** (top right) | Opens the update steps on this page. | No |
| **Quit** (top right) | Stops Brand Kit Importer. Your settings and the progress of an import are kept. If an import is running, it asks first. | No |

### What happens during an import

1. Brand Kit copies each file from SharePoint, a few at a time.
2. Copilot writes its own tags and description for each new file. The app waits a moment for that, usually less than half a minute for each group of files.
3. The app writes your tags and your description in one step. With **Add mine to Copilot's**, your description goes after Copilot's. With **Use only mine**, Copilot's tags and description are removed.
4. It reads them back, to be sure that Brand Kit kept them, and saves the progress.
5. At the end, and before each pause between batches, it refreshes the Brand Kit index, so Brand Kit shows the new tags and descriptions.

Files that are already in the kit are never added a second time.

**Sometimes Copilot writes nothing for a file.** In our tests that was about 1 of 10 icons. After a minute, the app finishes the file with only your tags and description. If you chose **Add mine to Copilot's**, the list says so.

### Refresh the Brand Kit index

Brand Kit's **Edit details** shows tags and descriptions from an index that Brand Kit updates on its own, so for a while it can show old values. Every import already refreshes it at the end. If **Edit details** still shows old tags or descriptions, select this button:

- If the index is up to date, nothing changes.
- If it is out of date, the app uploads a small temporary image named "index refresh probe", which makes Brand Kit rebuild the index, and then deletes it. This usually takes less than a minute. Sometimes Brand Kit misses it, and then the app tries again, for at most 5 minutes. Then reload Brand Kit in your browser.

## Download by hand

Use this if the installer cannot run on your computer, for example because your organization blocks scripts. Each file has everything the app needs, except the last one.

| Your computer | Download |
|---|---|
| **Windows** with an Intel or AMD processor (most PCs) | [brandkit-importer-0.3.0-windows-x64.zip](https://github.com/alexusa75/Copilot/releases/download/brandkit-importer-v0.3.0/brandkit-importer-0.3.0-windows-x64.zip) (43 MB) |
| **Windows** with an Arm processor (for example Snapdragon) | [brandkit-importer-0.3.0-windows-arm64.zip](https://github.com/alexusa75/Copilot/releases/download/brandkit-importer-v0.3.0/brandkit-importer-0.3.0-windows-arm64.zip) (39 MB) |
| **Mac** with Apple silicon (M1 or later) | [brandkit-importer-0.3.0-macos-arm64.tar.gz](https://github.com/alexusa75/Copilot/releases/download/brandkit-importer-v0.3.0/brandkit-importer-0.3.0-macos-arm64.tar.gz) (48 MB) |
| **Mac** with an Intel processor | [brandkit-importer-0.3.0-macos-x64.tar.gz](https://github.com/alexusa75/Copilot/releases/download/brandkit-importer-v0.3.0/brandkit-importer-0.3.0-macos-x64.tar.gz) (49 MB) |
| **Linux** x64 | [brandkit-importer-0.3.0-linux-x64.tar.gz](https://github.com/alexusa75/Copilot/releases/download/brandkit-importer-v0.3.0/brandkit-importer-0.3.0-linux-x64.tar.gz) (54 MB) |
| **Linux** Arm64 | [brandkit-importer-0.3.0-linux-arm64.tar.gz](https://github.com/alexusa75/Copilot/releases/download/brandkit-importer-v0.3.0/brandkit-importer-0.3.0-linux-arm64.tar.gz) (53 MB) |
| Any computer that **already has Node.js** 22.15 or later | [brandkit-importer-0.3.0-any-os-with-nodejs.zip](https://github.com/alexusa75/Copilot/releases/download/brandkit-importer-v0.3.0/brandkit-importer-0.3.0-any-os-with-nodejs.zip) (4.8 MB) |

**Not sure which one?**

- **Windows:** open **Settings** > **System** > **About** and look at **System type**. It says "x64-based processor" (Intel or AMD) or "ARM-based processor".
- **Mac:** open the Apple menu > **About This Mac**. "Chip Apple M..." means Apple silicon; "Processor ... Intel" means Intel.
- **Linux:** run `uname -m`. `x86_64` means x64; `aarch64` means Arm64.

Then follow [how to start it](docs/customer-guide.md#start-brand-kit-importer) in the customer guide. You also need Microsoft Edge or Google Chrome on the computer. To check a download, compare it with [SHA256SUMS.txt](https://github.com/alexusa75/Copilot/releases/download/brandkit-importer-v0.3.0/SHA256SUMS.txt) as [the guide explains](docs/customer-guide.md#check-the-download).

## Remove it

Quit the app and delete its folder and shortcuts. The exact places are on the [Windows](Windows/README.md#remove-it), [Mac](macOS/README.md#remove-it) and [Linux](Linux/README.md#remove-it) pages. Files you already imported stay in Brand Kit.

## Help

| What you see | What to do |
|---|---|
| The installer says that the download did not work | Your network may block it. [Download by hand](#download-by-hand) in your browser instead, or ask IT to allow `github.com` and `githubusercontent.com`. |
| Terminal shows an error that starts with `curl:` | GitHub or your network had a problem. Wait a minute and run the line again. If it keeps failing, [download by hand](#download-by-hand). |
| Terminal only shows `killed` | Something on the computer, usually security software, stopped the line. Make sure you use the line [on this page](#mac), because earlier versions had a different one. If it happens again, [download by hand](#download-by-hand) or ask IT. |
| Your organization blocks the installer or the app | Show IT the [admin and security page](docs/admin-security.md). It explains what the app does and what to allow. |
| After an update, the page still shows the old version | Close the browser tab and start Brand Kit Importer again. If it still shows the old version, you started an old copy: use the new shortcut or the new folder. |
| "The saved metadata does not match the intended tags" | This is version 0.2. [Update](#update-to-a-new-version), then [finish the import](#finish-an-import-that-stopped-in-version-02). |
| "The sign-in was not finished in time" | Select **Connect** again, sign in when the window opens, and wait until Brand Kit loads. You have 5 minutes. |
| A column is not found | Select one of the names under **Did you mean**, or open **Show all available columns**. |
| Some files are skipped | The plan shows the reason for each one: for example, Brand Kit does not accept WebP files or JPEG icons, or the file is already in the kit. |
| Some tags are missing | Brand Kit keeps 255 characters of tags for each file. The list says which tags were left out. Put the most important ones first in SharePoint, then import again with **Update their tags and description**. |
| Your tags or descriptions do not show in Brand Kit | Reload Brand Kit. If they still do not show, select **Refresh the Brand Kit index**, then reload it again. |

More answers are in the [customer guide](docs/customer-guide.md#troubleshooting). If you are still stuck, ask the person who shared this page with you.

## Good to know

- **For IT and security teams:** the [admin and security page](docs/admin-security.md) lists what runs, what it connects to, what it stores and how to control it.
- **Your data stays with you:** the app runs on your computer, signs in through Microsoft's own pages, and talks only to Microsoft 365. It reads your SharePoint folders and changes only the Brand Kit you choose, after you confirm.
- This is a community tool, not a Microsoft product, and it is provided as is. It uses the same private web services as the Brand Kit web app, which Microsoft can change without notice.
