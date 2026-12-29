# Brand Kit Importer customer guide

Brand Kit Importer 0.3.0 imports the images and icons in your SharePoint folders into a Microsoft 365 Copilot Brand Kit. Each file's tags come from one SharePoint column, and an optional second column holds its description. For each folder, you choose whether the tags and description Copilot writes in Brand Kit are kept, with yours added, or removed, so only yours remain, and whether files that are already in the Brand Kit are skipped or updated. It imports in batches and saves every step, so you can pause and continue at any time.

It runs on your own computer, as a page in your web browser, on Windows, macOS and Linux. It does not need GitHub Copilot, an AI assistant or administrator rights.

- [What you need](#what-you-need)
- [Prepare your SharePoint folders](#prepare-your-sharepoint-folders)
- [Install Brand Kit Importer](#install-brand-kit-importer)
- [Choose your download](#choose-your-download)
- [Check the download](#check-the-download)
- [Start Brand Kit Importer](#start-brand-kit-importer)
- [Use Brand Kit Importer](#use-brand-kit-importer)
- [Pause, resume and start over](#pause-resume-and-start-over)
- [What is kept on your computer](#what-is-kept-on-your-computer)
- [Command-line options](#command-line-options)
- [Update or remove Brand Kit Importer](#update-or-remove-brand-kit-importer)
- [Troubleshooting](#troubleshooting)

## What you need

- A work account with Microsoft 365 Copilot that can open Brand Kit (`https://copilot.cloud.microsoft/create/brandkit`), and at least one **Personal** Brand Kit that you can edit. Brand Kit Importer imports into Personal kits only.
- SharePoint Online folders with your images and icons, in the same Microsoft 365 organization as the account. The account only needs to be able to read them.
- **Microsoft Edge or Google Chrome**, installed in its usual location. Brand Kit Importer uses it only for the Microsoft sign-in window, with a separate profile of its own. The Brand Kit Importer page itself opens in your default browser, whichever it is.
- A desktop session: the first sign-in happens in a visible browser window.
- Windows 10 or later (64-bit), macOS 13.5 or later, or Linux with glibc 2.28 or later (for example Ubuntu 20.04, Debian 10 or Red Hat Enterprise Linux 8, or later) and the libatomic library (see [Linux](#linux)).

## Prepare your SharePoint folders

Use one folder for images, one for icons, or both. A folder can be a whole document library or a folder in one.

### Files

These are Brand Kit's own rules; Brand Kit Importer checks them before it imports anything:

| Folder | File types | Largest file |
|---|---|---|
| Images | PNG, JPEG (`.jpg`, `.jpeg`) and SVG | 50 MB |
| Icons | PNG and SVG | 50 MB; SVG icons 10 MB |

- Brand Kit does not accept WebP files yet: convert them to PNG or JPEG first. JPEG files in the Icons folder are skipped too: convert them to PNG, or put them in the Images folder. Other files (for example PDF) are skipped. The import plan lists each skipped file with the reason.
- Brand Kit refuses SVG files that contain scripts or other unsafe content, or more than 100,000 elements. Brand Kit Importer cannot see inside the files, so Brand Kit itself refuses such a file during the import. The import goes on with the other files and lists that one with the reason.
- A kit holds at most 4,000 images, icons, logos, templates and fonts (colors and brand voice do not count). Files that would go over the limit are skipped.
- Brand Kit works best with a focused set of assets: Microsoft recommends 100 to 250 images, each under 5 MB, 100 to 300 icons, and SVG icons under 200 KB.
- The file name without its extension becomes the name in Brand Kit: `Spring banner.png` becomes "Spring banner". When the kit already has an image (or icon) with that name, the picture is never added again. You choose whether that file is skipped or gets new tags and a new description (see [Files already in the Brand Kit](#files-already-in-the-brand-kit)).
- Select **Include subfolders** on the page to import the files in subfolders too.
- One import takes every file of the folder, up to 5,000, in batches of the size you choose (see [5. Batches](#5-batches)).

### The Tags field

One column holds all the tags of a file. Put one or more tags in it, separated by commas:

| Name | Tags |
|---|---|
| Spring banner.png | Blue, Product, Spring |
| Logo dark.png | Logo |
| Team photo.jpg | People, Office |

- A **Single line of text** column is the simplest. Choice columns (also with several selections), lookup and managed metadata columns work too: each selected value becomes a tag.
- Semicolons and line breaks also separate tags. Spaces around each tag are removed, a tag that appears twice is kept once (upper and lower case count as the same), and each tag keeps up to 100 characters.
- **Brand Kit keeps 255 characters of tags for each file**, counting 3 characters between one tag and the next. That is about 25 to 30 short tags. When a file has more, Brand Kit Importer writes the tags that fit, in their order, and the import plan and the list of files say which ones were left out. Put the most important tags first.
- A file whose Tags field is empty is still imported, without tags. **Validate all** and the import plan point those files out.
- On the page, enter the column name as SharePoint shows it. If the name is wrong, **Validate all** shows the closest names under **Did you mean** (select one to use it), and **Show all available columns** lists every column of the library.

### The Description field (optional)

- A text column: single line, multiple lines or rich text (rich text is reduced to plain text).
- Brand Kit keeps 255 characters of description at most, together with Copilot's when both are kept, so a long description is cut at a word.
- Whether it is added after Copilot's description or replaces it depends on the next choice.

### Copilot's tags and description

A little after each file is uploaded, Copilot writes its own tags and description for it in Brand Kit, for example the tags `abstract | waves | Blue` and the description "An abstract composition of flowing waves in blue and white." For each folder, choose what happens to them:

| Choice | Copilot's tags | Copilot's description | Your tags | Your description |
|---|---|---|---|---|
| **Add mine to Copilot's** (the default) | Kept | Kept | Added | Added after Copilot's, as `Copilot text -- your text` |
| **Use only mine** | Removed | Removed | Added | Becomes the description. A file whose Description field is empty gets no description. |

- Brand Kit Importer makes the change after Copilot has written its own tags and description, because Copilot can otherwise write over it. This usually takes a few seconds.
- For some files, Copilot writes nothing (about 1 of 10 icons in our tests). Brand Kit Importer waits one minute for it, and then finishes the file with only your tags and description. It looks once more before the import ends. With **Add mine to Copilot's**, the list says for which files this happened.
- With **Use only mine**, the change is the same one Brand Kit makes when you remove Copilot's tags and edit the description yourself in Brand Kit's **Edit details**.

### Files already in the Brand Kit

Files are matched by their name, separately for images and icons. For each folder, choose what happens to the files that are already in the kit:

| Choice | What happens |
|---|---|
| **Skip them** (the default) | They stay exactly as they are. |
| **Update their tags and description** | Their tags and description are replaced with the ones in SharePoint. The picture stays as it is. |

- **Update** replaces every tag you or someone else added in Brand Kit, not only the ones from an earlier import. The import plan shows what each file has now and what replaces it, and how many files are already right, before you confirm. It cannot be undone.
- A field that is empty in SharePoint never erases your tags or a text of yours.
- With **Add mine to Copilot's**, Copilot's tags and its part of the description are kept, and only your part is replaced.
- With **Use only mine**, Copilot's tags are removed, and the description becomes the one in SharePoint. If SharePoint has none, Brand Kit Importer removes only Copilot's part of a description that has both (`Copilot text -- your text`). Any other text stays, because the app cannot know who wrote it.
- A file that already has the right tags and description is not written again. The list shows it as **Already right**.
- When the kit has two images (or icons) with the same name, neither is changed, because the app cannot know which one you mean. The plan says so.

## Install Brand Kit Importer

The quickest way is the installer for your system, on the [Brand Kit Importer page](https://github.com/alexusa75/Copilot/tree/master/BrandKit#install-it). It finds the right version, shows everything it will install, asks before it changes anything, and adds shortcuts. Then continue with [Use Brand Kit Importer](#use-brand-kit-importer).

To install it by hand, for example because your organization blocks scripts, follow the next three sections: choose your download, check it, and start it.

## Choose your download

The files are under [Download by hand](https://github.com/alexusa75/Copilot/tree/master/BrandKit#download-by-hand) on the Brand Kit Importer page. Every one except the last includes a private copy of Node.js, so you do not need to install it.

| Your computer | File |
|---|---|
| Windows on an Intel or AMD processor (most PCs) | `brandkit-importer-0.3.0-windows-x64.zip` |
| Windows on Arm (for example Snapdragon laptops) | `brandkit-importer-0.3.0-windows-arm64.zip` |
| Mac with Apple silicon (M1 or later) | `brandkit-importer-0.3.0-macos-arm64.tar.gz` |
| Mac with an Intel processor | `brandkit-importer-0.3.0-macos-x64.tar.gz` |
| Linux on x64 | `brandkit-importer-0.3.0-linux-x64.tar.gz` |
| Linux on Arm64 | `brandkit-importer-0.3.0-linux-arm64.tar.gz` |
| Any computer that already has Node.js 22.15 or later | `brandkit-importer-0.3.0-any-os-with-nodejs.zip` |

To find out which one you need:

- **Windows:** Settings > System > About. "System type" says x64-based processor or ARM-based processor. Windows on Arm can also run the x64 download, more slowly.
- **macOS:** Apple menu > About This Mac. "Chip" followed by Apple M1, M2 and so on means Apple silicon; "Processor" followed by Intel means Intel.
- **Linux:** run `uname -m`. `x86_64` means x64; `aarch64` means Arm64.

## Check the download

`SHA256SUMS.txt`, next to the downloads, lists the SHA-256 checksum of every file. To make sure a file arrived complete and unchanged, download `SHA256SUMS.txt` to the same folder and compare:

- **Windows** (PowerShell, in the folder with the download):

  ```powershell
  Get-FileHash .\brandkit-importer-0.3.0-windows-x64.zip -Algorithm SHA256
  ```

  The Hash value must match the text before the file name in `SHA256SUMS.txt` (upper or lower case does not matter).
- **macOS** (Terminal, in the folder with both files): `shasum -a 256 --ignore-missing -c SHA256SUMS.txt` prints the file name and `OK`.
- **Linux** (in the folder with both files): `sha256sum --ignore-missing -c SHA256SUMS.txt` prints the file name and `OK`.

## Start Brand Kit Importer

If you used the installer, start **Brand Kit Importer** from the Start menu or the desktop (Windows), with Spotlight (macOS), or from the applications menu (Linux). The steps below are for a package you downloaded by hand.

### Windows

1. Before you extract it, right-click the downloaded .zip file and select **Properties**. If the General tab shows **Unblock** ("This file came from another computer"), check it and select **OK**. This avoids most security prompts in step 3.
2. Right-click the .zip file, select **Extract All**, and extract it to a folder you keep, for example Documents. Start it only from the extracted folder, not from inside the .zip file.
3. Open the extracted **Brand Kit Importer** folder and double-click **Start Brand Kit Importer.cmd** (it can show as "Start Brand Kit Importer", type Windows Command Script).
   - If **Windows protected your PC** appears, select **More info**, then **Run anyway**.
   - If **Open File - Security Warning** appears, select **Run**.
4. A window named **Brand Kit Importer** opens, and then your browser opens the Brand Kit Importer page. Keep that window open while you use Brand Kit Importer; you can minimize it.

Tip: for a desktop shortcut, right-click **Start Brand Kit Importer.cmd** and select **Send to** > **Desktop (create shortcut)** (on Windows 11, select **Show more options** first).

### macOS

1. Double-click the downloaded .tar.gz file in Finder. It extracts a **Brand Kit Importer** folder. Move that folder to a folder you keep, for example Documents.
2. The first time only, allow it to run. Brand Kit Importer is not signed by an Apple-registered developer, so macOS blocks it because it was downloaded from the internet. Open **Terminal** (Applications > Utilities) and run this command, changing the path if you put the folder somewhere else:

   ```sh
   xattr -dr com.apple.quarantine ~/Documents/"Brand Kit Importer"
   ```

   It removes the "downloaded from the internet" mark from that folder only.

   Without Terminal: double-click **Start Brand Kit Importer.command**, close the message that macOS shows, then open **System Settings** > **Privacy & Security**, scroll down and select **Open Anyway** next to the message about the file, and confirm. If macOS then blocks **node**, do the same for it.
3. Double-click **Start Brand Kit Importer.command**. Terminal opens a window, and then your browser opens the Brand Kit Importer page. Keep the Terminal window open while you use Brand Kit Importer.

If macOS asks whether Terminal may access files in your Documents, Downloads or Desktop folder, select **Allow**: Brand Kit Importer runs from that folder.

### Linux

1. Extract the archive: `tar -xzf brandkit-importer-0.3.0-linux-x64.tar.gz` (or the linux-arm64 file).
2. Start it: `"./Brand Kit Importer/start.sh"`
3. Your browser opens the Brand Kit Importer page. If it does not, open the address shown in the terminal. Keep the terminal open while you use Brand Kit Importer.

If `start.sh` says that the libatomic library is missing, install it, then start Brand Kit Importer again: `sudo apt install libatomic1` on Debian and Ubuntu, or `sudo dnf install libatomic` on Fedora and Red Hat.

For the sign-in, Google Chrome or Microsoft Edge must be installed, for example the `google-chrome-stable` or `microsoft-edge-stable` package. Microsoft Edge for Linux exists only for x64, so on Arm64 use Google Chrome. To sign in with another Chromium-based browser, give its full path: `BRANDKIT_BROWSER_PATH=/usr/bin/chromium "./Brand Kit Importer/start.sh"`.

### Any computer with Node.js 22.15 or later

The `any-os-with-nodejs.zip` download is much smaller because it uses the Node.js installed on the computer. Check the version with `node --version`; if it is older than 22.15, install the LTS version from <https://nodejs.org>, or use the download for your computer instead.

Extract it, then start it the same way as above: **Start Brand Kit Importer.cmd** on Windows, **Start Brand Kit Importer.command** on macOS (allow it as in the macOS steps), or `./start.sh` on Linux (`sh start.sh` if your extraction tool did not keep it executable).

## Use Brand Kit Importer

The page has numbered cards. Work through them from top to bottom. Nothing in Brand Kit changes until you confirm an import or a follow-up action.

### 1. Connection

1. Enter your work account (UPN), for example `name@contoso.com`. The **Tenant ID** is filled in from the account's domain; you can also type the domain or the tenant ID yourself.
2. Select **Connect**.
3. The first time, a sign-in window opens, within about 20 seconds. It is Microsoft Edge or Google Chrome with Brand Kit Importer's own profile, separate from your everyday browser, and it opens for the account you entered. Sign in as usual, including any multifactor authentication your organization asks for, and wait until Brand Kit loads. The window then closes by itself, and the page shows that you are connected. You have 5 minutes to finish.
4. That sign-in also covers SharePoint for as long as Brand Kit Importer runs. If Microsoft asks **Stay signed in?**, choosing **Yes** can let Brand Kit Importer sign in by itself the next times you start it, if your organization allows it. Some organizations ask you to sign in each time anyway. With **No**, you sign in again each time you start Brand Kit Importer.

**Sign out and sign in again** removes the saved sign-in from this computer, for example to use another account.

### 2. Brand Kit

Choose the kit to import into. Your Personal kits are listed; kits you can only view are shown but cannot be chosen.

### 3. Images library and 4. Icons library

Fill in one or both:

- **SharePoint folder address:** open the folder in SharePoint and copy the address from your browser's address bar. Library view addresses (with `AllItems.aspx?id=...`) work too.
- **Tags field:** the column with the tags (see [The Tags field](#the-tags-field)).
- **Description field** (optional): the column with your description text.
- **Copilot's tags and description:** **Add mine to Copilot's** or **Use only mine** (see [Copilot's tags and description](#copilots-tags-and-description)).
- **Images (or Icons) already in the Brand Kit:** **Skip them** or **Update their tags and description** (see [Files already in the Brand Kit](#files-already-in-the-brand-kit)).
- **Include subfolders** (optional).

### 5. Batches

The app imports a batch of files at a time.

- **Images in each batch** and **Icons in each batch:** from 1 to 500 (50 when you start). Every file is imported, in as many batches as needed. Images come first, then icons.
- **When a batch finishes:**
  - **Go on with the next batch:** all batches run one after the other, without stopping.
  - **Pause until I select Continue:** the import stops after each batch, so you can check it in Brand Kit before the next one (see [Pause, resume and start over](#pause-resume-and-start-over)).

Smaller batches are useful when you want to check the result often. The size makes little difference to the total time.

### Validate all

Checks everything without changing anything: the sign-in, the kit, each folder, the supported files, the Tags field (how many files have tags, how many have more than one, and the tags found), the Description field, and what happens to Copilot's tags and description. Each item shows pass or fail, with what to fix. **Use only mine** without a Description field shows a warning, because those files will have no description.

Reading a SharePoint folder needs a SharePoint sign-in with the same account. Brand Kit Importer does it in the background with your Connect sign-in. If SharePoint still needs you, for example because your organization asks again for SharePoint, a sign-in window opens for your account, like the one for Brand Kit: sign in there and wait until the folder loads (up to 5 minutes). The window then closes by itself.

### Preview import (dry run)

Lists each file with what will happen to it: **Import** (new in the kit), **Update** (already in the kit) or **Finish** (left half done by an earlier import), with its name in Brand Kit, its tags and its description. For a file that is already in the kit, it also shows its tags and description now. Skipped files are listed with the reason. Nothing is uploaded.

### Import to Brand Kit

1. Select **Import to Brand Kit...**. Brand Kit Importer checks everything again and shows the plan: the kit, each file with its tags and description, the skipped files with the reason, and the batches.
2. Choose **All files**, or **Only the first** *n* **files of each library** to try a small test first.
3. Select the green button under the plan and confirm. This is the step that changes the kit.
4. Follow the progress: how many files are done, imported or updated, how many have your tags and your description written, how many failed, and how many are left. The **Batches** table shows each batch; select one to see its files.
5. At the end, the page says what was done. If some files failed, the list shows each one with the reason:
   - If you can correct the files or their tags in SharePoint, do that, then select **Import to Brand Kit...** again. It reads the folder anew, and files that are done are not added again.
   - If the problem was only temporary, select **Try these files again**.

Keep the Brand Kit Importer window open and the computer awake until the import finishes. You can close the browser tab and open the page again by starting Brand Kit Importer once more.

**What the app does for each group of 20 files:** Brand Kit copies them from SharePoint, a few at a time, and the app adds them to the kit. As soon as Copilot has written its own tags and description for a file, the app writes yours in one step, reads them back to be sure that Brand Kit kept them, and saves the progress. At the end of the import, and before each pause between batches, it refreshes the Brand Kit index.

### Brand Kit index

Brand Kit's **Edit details** shows tags and descriptions from an index that Brand Kit rebuilds after uploads. Each import refreshes it. If Edit details still shows old tags or descriptions, select **Refresh the Brand Kit index**, then reload Brand Kit in your browser. When the index is out of date, a small temporary image named "index refresh probe" is uploaded and deleted again so that Brand Kit rebuilds it. This usually takes less than a minute. Sometimes Brand Kit misses it, and then the app tries again, for at most 5 minutes. If the index is still old after that, the page says so: the files are complete, and you can refresh the index again later.

### Save configuration

Saves the account, kit, folders, fields, choices and batches, so the page is filled in the next time you start Brand Kit Importer.

### Quit

Select **Quit** at the top right to stop Brand Kit Importer, then close the browser tab. Closing the Brand Kit Importer window (Terminal on macOS) also stops it.

Closing only the browser tab does not stop Brand Kit Importer. To get the page back, start Brand Kit Importer again: it opens the page of the copy that is already running.

If an import is running, the page asks first. The progress is saved, so you can resume the import later.

## Pause, resume and start over

Brand Kit Importer saves the progress of the last import into each Brand Kit on your computer: which files are in the kit, and which of them have their tags and description. When you continue, it first compares that with what the kit really has, so nothing is imported or written twice.

### Continue after a batch

With **Pause until I select Continue**, the import stops when a batch is complete, and the page shows what to do:

1. Check the files of the batch in Brand Kit, if you want: open the kit and reload the page. Their tags and descriptions are complete.
2. Select **Continue with batch 2 of 4** (or the number that is next).
3. Or select **Run the remaining 3 batches without pausing**.

You can also change this while an import runs, with **Pause after each batch**.

### Pause it yourself

Select **Pause**. The files that are already in the kit are finished first, up to 20 files, so none stays without its tags. To stop at once, select **Pause now**; those files are finished when you resume.

### When something goes wrong

| What happens | What the app does | How to go on |
|---|---|---|
| Brand Kit refuses a file | The import goes on with the others. The file is listed under **Failed** with the reason. | Correct the file in SharePoint if you can, then select **Import to Brand Kit...** again: files that are done are not added again. |
| Brand Kit or the network has a short problem | It tries the same step again up to 4 times, over about half a minute, and once more after the last batch. | Nothing to do. |
| Brand Kit or the network does not come back | When 3 files in a row have this problem, the import pauses. No file is marked as failed for it. | Select **Resume import** when it works again. |
| Copying 10 files in a row fails, or writing the tags of 10 files in a row, for any reason | The import pauses, because the problem is probably not the files. The page shows the last reason. | Read the reason, then select **Resume import**. |
| Your sign-in expired | The app first tries to renew it by itself. If that needs you, a sign-in window opens. If it is not finished in time, the import pauses. | Select **Sign in and resume**. |
| The app was closed, or the computer restarted | The progress is kept. | Start the app. The page says that an import is not finished: select **Show it**, then **Resume import**. |

### Changes in SharePoint while an import is paused

An import uses the files, tags and descriptions that its plan showed when you confirmed it, also after a pause. If you change them in SharePoint in the meantime, finish the import first. Then import again with **Update their tags and description**: only the files that differ are changed.

### Start from scratch

Select **Clear progress and start over...** and confirm. Brand Kit Importer forgets the import into this kit, so it cannot be resumed. Nothing changes in Brand Kit: the files that are already there stay.

A new import then looks at the kit again. Choose for each folder whether the files that are already in the kit are skipped or get their tags and description from SharePoint again. To also remove the files themselves, delete them in Brand Kit.

Starting another import into the same kit also replaces the saved progress of the last one. The plan tells you when that one was not finished.

## What is kept on your computer

Brand Kit Importer keeps its data in one folder:

| Computer | Data folder |
|---|---|
| Windows | `%LOCALAPPDATA%\BrandKitImporter` (for example `C:\Users\you\AppData\Local\BrandKitImporter`) |
| macOS | `~/Library/Application Support/BrandKitImporter` |
| Linux | `~/.local/state/BrandKitImporter` (or `$XDG_STATE_HOME/BrandKitImporter`) |

| In the data folder | What it is |
|---|---|
| `profile` | The sign-in browser profile, which keeps your sign-in when your organization allows it. Sign out deletes it. |
| `import-config.json` | Your saved settings: account, tenant, kit, folders, fields, choices and batches. |
| `imports` | The progress of the last import into each Brand Kit: the files, their tags and descriptions, and what is done. **Clear progress and start over** deletes it for the chosen kit. |
| `operations` | Only if you used version 0.2: its records of imports. The new version uses them to finish files that were left half done, and then deletes them. |
| `instance.json` | Only while Brand Kit Importer runs: the address of its page, so that starting it again opens that page. |

Apart from the app's own folder, and the shortcuts if you used the installer, Brand Kit Importer writes nothing else on your computer: no registry entries, no services, no scheduled tasks and no changes to your everyday browser. It sends no usage data.

## Command-line options

You do not need these for normal use. Open a terminal in the Brand Kit Importer folder and add them after the Start file. The installer puts that folder in `%LOCALAPPDATA%\Programs` (Windows), `~/Applications` (macOS) or `~/.local/share/brandkit-importer` (Linux).

- Windows: type `cmd` in the File Explorer address bar of the folder and press Enter, then run for example `"Start Brand Kit Importer.cmd" doctor`.
- macOS: in Terminal, `cd` to the folder, then run `./"Start Brand Kit Importer.command" doctor`.
- Linux: `./start.sh doctor`.

| Option | What it does |
|---|---|
| `doctor` | Checks this computer: Node.js, the settings, the data folder and the sign-in browser (it starts the browser hidden for a moment). Add `--no-browser` to skip starting it. |
| `--no-open` | Starts without opening a browser. Open the address shown in the window. |
| `--port 8080` | Uses this port instead of a free one. |
| `--config <file>` | Reads and saves the settings in another file. |
| `reset --yes` | Signs out by deleting the saved sign-in. Quit Brand Kit Importer first. |
| `--version`, `--help` | Shows the version or the help. |

Settings for IT, such as allowing only your organization's tenant or using a proxy server, are in [admin and security](admin-security.md).

## Update or remove Brand Kit Importer

### Update

Your sign-in, settings and import records are in the data folder, not in the app's folder, so an update keeps them.

1. **See which version you have.** It is at the top right of the page. **Get updates**, below it (from version 0.3.0 on), opens the page with the newest version.
2. **Select Quit** on the page and close the browser tab. If an import is running, let it finish or pause it first.
3. **Install the new version over the old one:**
   - **Windows, with the installer:** download the installer again from the [Brand Kit Importer page](https://github.com/alexusa75/Copilot/tree/master/BrandKit#windows), extract it and double-click **Install Brand Kit Importer**. An installer you downloaded before installs its own, older version.
   - **Mac or Linux, with the installer:** run the line on the page again, for [Mac](https://github.com/alexusa75/Copilot/tree/master/BrandKit#mac) or [Linux](https://github.com/alexusa75/Copilot/tree/master/BrandKit#linux).
   - **By hand:** download the new file (see [Choose your download](#choose-your-download)), extract it to a new folder and start it from there (see [Start Brand Kit Importer](#start-brand-kit-importer)). On a Mac, run the `xattr` command for the new folder. When it works, delete the old folder, and make a new shortcut if you had one.
4. **Start Brand Kit Importer** and look at the version at the top right.

**If an import had stopped in version 0.2:** select **Connect** and choose the same Brand Kit. The page says how many files were left without all of your tags and your description. Select **Finish these files**, and then **Import to Brand Kit...** for the files that were not started.

### Remove

1. Select **Quit** on the page.
2. Delete the Brand Kit Importer folder and, if you used the installer, its shortcuts. The [Windows](https://github.com/alexusa75/Copilot/tree/master/BrandKit/Windows#remove-it), [Mac](https://github.com/alexusa75/Copilot/tree/master/BrandKit/macOS#remove-it) and [Linux](https://github.com/alexusa75/Copilot/tree/master/BrandKit/Linux#remove-it) pages show where they are.
3. Delete the data folder (see [What is kept on your computer](#what-is-kept-on-your-computer)). This removes the saved sign-in, settings and import records.

The files already imported stay in Brand Kit.

## Troubleshooting

| What you see | What to do |
|---|---|
| The installer stops | Its message says why and what to do. You can always install it by hand instead: see [Choose your download](#choose-your-download). |
| Mac: Terminal only shows `killed` | Something on the Mac, usually security software, stopped the installer line. Use the line that is on the [Brand Kit Importer page](https://github.com/alexusa75/Copilot/tree/master/BrandKit#mac) now; earlier versions had a different one. If it happens again, install it by hand or ask IT. |
| After an update, the page still shows the old version | Close the browser tab and start Brand Kit Importer again. If it still shows the old version, you started an old copy: use the new shortcut, or the folder you extracted last. |
| Windows: **Windows protected your PC** | Select **More info**, then **Run anyway**. Unblocking the .zip file before extracting it avoids this (see [Windows](#windows)). |
| Windows: the Start file is blocked by your organization | An application control policy blocks it. Ask IT; [admin and security](admin-security.md) explains what to allow. |
| macOS: "cannot be opened because it is from an unidentified developer", "Apple could not verify..." or "not opened" | Run the `xattr` command from the [macOS](#macos) steps, or use **Open Anyway** in System Settings > Privacy & Security. |
| Linux: `Permission denied`, or "The files lost their permissions" | Extract the archive again with `tar -xzf`, which keeps the permissions. With the any-OS package, you can also run `sh start.sh`. |
| Linux: `libatomic.so.1: cannot open shared object file` | Install the libatomic library (see [Linux](#linux)), then start Brand Kit Importer again. |
| Linux: a message that `GLIBC_2.28` (or a later version) is not found | This Linux version is too old. Brand Kit Importer needs glibc 2.28 or later. |
| The browser does not open | Open the address shown in the Brand Kit Importer window. It starts with `http://127.0.0.1`. |
| The page says "Start Brand Kit Importer again to open this page" | The address belongs to an earlier start. Start Brand Kit Importer again; it opens the right page. |
| Neither Microsoft Edge nor Google Chrome was found | Install one of them, then start Brand Kit Importer again. |
| The sign-in window does not open, or closes at once | Run `doctor` (see [Command-line options](#command-line-options)) and check the **Sign-in browser** line. |
| "The sign-in was not finished in time" | Finish signing in in the sign-in window and wait until Brand Kit loads, then select **Connect** again. |
| `ACCOUNT_MISMATCH` or `WRONG_TENANT` | This computer is signed in with another account or organization. Select **Sign out and sign in again**, then sign in with the account shown on the page. |
| `SHAREPOINT_SIGN_IN_REQUIRED` | The SharePoint sign-in window was not finished in time (5 minutes). Select **Validate all** again and finish signing in there. |
| `SHAREPOINT_SIGN_IN_FAILED` | SharePoint refused the sign-in. The message names the account SharePoint saw and its reason. Check that the account you connected with can open the folder in your browser. |
| `SHAREPOINT_ACCOUNT_MISMATCH` | SharePoint is still signed in with another account in Brand Kit Importer's profile. Select **Sign out and sign in again**, then sign in with the account shown on the page. |
| `SHAREPOINT_ACCESS_DENIED` | SharePoint signed in with your account, but the account cannot read that library or folder. Ask the site owner for access. |
| `PROFILE_IN_USE` | Another Brand Kit Importer, or its sign-in window, is still open. Quit it and close the window, then try again. |
| No kit can be chosen | You need a Personal Brand Kit that you can edit. Create one in Brand Kit, then select **Connect** again. |
| A column is not found | Select one of the names under **Did you mean**, or open **Show all available columns** under the result. |
| Files are skipped | The reason is shown for each file in the import plan: a file type Brand Kit does not accept (WebP, JPEG icons, others), larger than Brand Kit's limit (50 MB, SVG icons 10 MB), empty, already in the kit, or over the kit's 4,000-asset limit. |
| "The saved metadata does not match the intended tags", and the import stopped | This is version 0.2. It stopped when a file had more tags than Brand Kit keeps. [Update](#update-or-remove-brand-kit-importer): the page then offers to finish the files that were left half done. |
| "room for 24 of 26 tags", or some tags are missing | Brand Kit keeps 255 characters of tags for each file, and the message lists the tags that were left out. Put the most important tags first in SharePoint, or use fewer, then import again with **Update their tags and description**. |
| "This file is an SVG: Brand Kit refuses SVG files that contain scripts..." | Brand Kit refused that SVG; the other files are imported. Open it in a graphics app, save it again as a plain SVG (without scripts) and put it in the SharePoint folder. Then select **Import to Brand Kit...** again: files that are done are not added again. |
| The import is paused, or the page says that an import is not finished | See [Pause, resume and start over](#pause-resume-and-start-over). Nothing is imported twice when you resume. |
| "Copilot did not write its own tags and description for this file, so it has only yours" | Nothing to do. Copilot sometimes writes nothing for a file, also when you add the file in Brand Kit yourself. |
| Copilot's tags are there again for a file with **Use only mine** | Copilot wrote them after the import had ended. Import again with **Update their tags and description**: only the files that differ are changed. |
| "Another copy of Brand Kit Importer is importing into this Brand Kit" | Wait until that import finishes, or quit the other copy. |
| Tags or descriptions do not show in Brand Kit's **Edit details**, or it still shows Copilot's after **Use only mine** | Select **Refresh the Brand Kit index**, then reload Brand Kit in your browser. |
| `UPLOAD_FAILED_IN_SERVICE` | Brand Kit could not store a file. This has been a temporary Brand Kit problem: select **Try these files again** later. |
| Errors about the network, certificates or a proxy | Brand Kit Importer connects to Microsoft directly from your computer. If your organization uses a proxy server, ask IT to set it up as described in [admin and security](admin-security.md#network-and-proxy). |
| `Port ... is already in use` | Start it without `--port`, or choose another port. |

If something else goes wrong, run `doctor` and send its output, together with the message shown on the page or in the Brand Kit Importer window, to the person who gave you Brand Kit Importer.
