# Brand Kit Importer customer guide

Brand Kit Importer 0.2.3 imports the images and icons in your SharePoint folders into a Microsoft 365 Copilot Brand Kit. Each file's tags come from one SharePoint column, and an optional second column holds its description. For each folder, you choose whether the tags and description Copilot writes in Brand Kit are kept, with yours added, or removed, so only yours remain.

It runs on your own computer, as a page in your web browser, on Windows, macOS and Linux. It does not need GitHub Copilot, an AI assistant or administrator rights.

- [What you need](#what-you-need)
- [Prepare your SharePoint folders](#prepare-your-sharepoint-folders)
- [Install Brand Kit Importer](#install-brand-kit-importer)
- [Choose your download](#choose-your-download)
- [Check the download](#check-the-download)
- [Start Brand Kit Importer](#start-brand-kit-importer)
- [Use Brand Kit Importer](#use-brand-kit-importer)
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
- Brand Kit refuses SVG files that contain scripts or other unsafe content, or more than 100,000 elements. Brand Kit Importer cannot see inside the files, so Brand Kit itself refuses such a file during the import: the import then stops at that file and names it (see [Troubleshooting](#troubleshooting)).
- A kit holds at most 4,000 images, icons, logos, templates and fonts (colors and brand voice do not count). Files that would go over the limit are skipped.
- Brand Kit works best with a focused set of assets: Microsoft recommends 100 to 250 images, each under 5 MB, 100 to 300 icons, and SVG icons under 200 KB.
- The file name without its extension becomes the name in Brand Kit: `Spring banner.png` becomes "Spring banner". A file is skipped when the kit already has an image (or icon) with that name, so importing again never creates duplicates.
- Select **Include subfolders** on the page to import the files in subfolders too.
- One import takes up to 200 files from each folder. Run the import again for the rest.

### The Tags field

One column holds all the tags of a file. Put one or more tags in it, separated by commas:

| Name | Tags |
|---|---|
| Spring banner.png | Blue, Product, Spring |
| Logo dark.png | Logo |
| Team photo.jpg | People, Office |

- A **Single line of text** column is the simplest. Choice columns (also with several selections), lookup and managed metadata columns work too: each selected value becomes a tag.
- Semicolons and line breaks also separate tags. Spaces around each tag are removed, a tag that appears twice is kept once (upper and lower case count as the same), each tag keeps up to 100 characters, and a file keeps up to 50 tags.
- A file whose Tags field is empty is still imported, without tags. **Validate all** and the import plan point those files out.
- On the page, enter the column name as SharePoint shows it. If the name is wrong, **Validate all** shows the closest names under **Did you mean** (select one to use it), and **Show all available columns** lists every column of the library.

### The Description field (optional)

- A text column: single line, multiple lines or rich text (rich text is reduced to plain text).
- Brand Kit keeps 256 characters of description at most, so a long description is cut at a word.
- Whether it is added after Copilot's description or replaces it depends on the next choice.

### Copilot's tags and description

A little after each file is uploaded, Copilot writes its own tags and description for it in Brand Kit, for example the tags `abstract | waves | Blue` and the description "An abstract composition of flowing waves in blue and white." For each folder, choose what happens to them:

| Choice | Copilot's tags | Copilot's description | Your tags | Your description |
|---|---|---|---|---|
| **Add mine to Copilot's** (the default) | Kept | Kept | Added | Added after Copilot's, as `Copilot text -- your text` |
| **Use only mine** | Removed | Removed | Added | Becomes the description. A file whose Description field is empty gets no description. |

- Brand Kit Importer makes the change after Copilot has written its own tags and description, so Copilot does not write them again. This usually takes seconds to a few minutes. Files Copilot has not finished when the import ends are kept under **After an import**, and you finish them later with **Finish waiting files** (see [After an import](#after-an-import)).
- With **Use only mine**, the change is the same one Brand Kit makes when you remove Copilot's tags and edit the description yourself in Brand Kit's **Edit details**.
- Your own tags are never changed by this step.

## Install Brand Kit Importer

The quickest way is the installer for your system, on the [Brand Kit Importer page](https://github.com/alexusa75/Copilot/tree/master/BrandKit#install-it). It finds the right version, shows everything it will install, asks before it changes anything, and adds shortcuts. Then continue with [Use Brand Kit Importer](#use-brand-kit-importer).

To install it by hand, for example because your organization blocks scripts, follow the next three sections: choose your download, check it, and start it.

## Choose your download

The files are under [Download by hand](https://github.com/alexusa75/Copilot/tree/master/BrandKit#download-by-hand) on the Brand Kit Importer page. Every one except the last includes a private copy of Node.js, so you do not need to install it.

| Your computer | File |
|---|---|
| Windows on an Intel or AMD processor (most PCs) | `brandkit-importer-0.2.3-windows-x64.zip` |
| Windows on Arm (for example Snapdragon laptops) | `brandkit-importer-0.2.3-windows-arm64.zip` |
| Mac with Apple silicon (M1 or later) | `brandkit-importer-0.2.3-macos-arm64.tar.gz` |
| Mac with an Intel processor | `brandkit-importer-0.2.3-macos-x64.tar.gz` |
| Linux on x64 | `brandkit-importer-0.2.3-linux-x64.tar.gz` |
| Linux on Arm64 | `brandkit-importer-0.2.3-linux-arm64.tar.gz` |
| Any computer that already has Node.js 22.15 or later | `brandkit-importer-0.2.3-any-os-with-nodejs.zip` |

To find out which one you need:

- **Windows:** Settings > System > About. "System type" says x64-based processor or ARM-based processor. Windows on Arm can also run the x64 download, more slowly.
- **macOS:** Apple menu > About This Mac. "Chip" followed by Apple M1, M2 and so on means Apple silicon; "Processor" followed by Intel means Intel.
- **Linux:** run `uname -m`. `x86_64` means x64; `aarch64` means Arm64.

## Check the download

`SHA256SUMS.txt`, next to the downloads, lists the SHA-256 checksum of every file. To make sure a file arrived complete and unchanged, download `SHA256SUMS.txt` to the same folder and compare:

- **Windows** (PowerShell, in the folder with the download):

  ```powershell
  Get-FileHash .\brandkit-importer-0.2.3-windows-x64.zip -Algorithm SHA256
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

1. Extract the archive: `tar -xzf brandkit-importer-0.2.3-linux-x64.tar.gz` (or the linux-arm64 file).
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
- **Include subfolders** (optional).

### Validate all

Checks everything without changing anything: the sign-in, the kit, each folder, the supported files, the Tags field (how many files have tags, how many have more than one, and the tags found), the Description field, and what happens to Copilot's tags and description. Each item shows pass or fail, with what to fix. **Use only mine** without a Description field shows a warning, because those files will have no description.

Reading a SharePoint folder needs a SharePoint sign-in with the same account. Brand Kit Importer does it in the background with your Connect sign-in. If SharePoint still needs you, for example because your organization asks again for SharePoint, a sign-in window opens for your account, like the one for Brand Kit: sign in there and wait until the folder loads (up to 5 minutes). The window then closes by itself.

### Preview import (dry run)

Lists each file with its name in Brand Kit, its tags and its description: the text added after Copilot's, or, with **Use only mine**, the description it will have. Nothing is uploaded.

### Import to Brand Kit

1. Select **Import to Brand Kit...**. Brand Kit Importer checks everything again and shows the plan: the kit, each file to import with its tags and description text, and the skipped files with the reason.
2. Choose **All files**, or **Only the first** *n* **files of each library** to try a small test batch first.
3. Select the **Import** button under the plan and confirm. This is the step that changes the kit.
4. Follow the progress. Brand Kit copies each file from SharePoint, and Brand Kit Importer writes the tags and checks them. It then waits up to 2 minutes for each batch of 20 files for Copilot's own tags and description, and adds your description after Copilot's, or, with **Use only mine**, removes Copilot's tags and description. At the end it refreshes the Brand Kit index.
5. The summary shows what was imported, skipped and failed. If Brand Kit refuses a file, the import stops in that batch of 20 files and names the file; none of that batch's files are added, and the next import adds the others.

Keep the page and the Brand Kit Importer window open until the import finishes. Running the import again is safe: files already in the kit are skipped.

### After an import

- **Finish waiting files:** finishes the files Copilot had not finished when an import ended. It adds your description after Copilot's, or, for folders set to **Use only mine**, removes Copilot's tags and description. The card shows how many files are waiting for the chosen kit. Try again later if some are still waiting.
- **Refresh the Brand Kit index:** Brand Kit's **Edit details** shows tags and descriptions from an index that Brand Kit rebuilds after uploads. Each import refreshes it. If Edit details still shows old tags or descriptions, select this, then reload Brand Kit in your browser. When the index is out of date, a small temporary image named "index refresh probe" is uploaded and deleted again so that Brand Kit rebuilds it. This takes up to 3 minutes.

### Save configuration

Saves the account, kit, folders, fields and the choice for Copilot's tags and description, so the page is filled in the next time you start Brand Kit Importer.

### Quit

Select **Quit** at the top right to stop Brand Kit Importer, then close the browser tab. Closing the Brand Kit Importer window (Terminal on macOS) also stops it.

Closing only the browser tab does not stop Brand Kit Importer. To get the page back, start Brand Kit Importer again: it opens the page of the copy that is already running.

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
| `import-config.json` | Your saved settings: account, tenant, kit, folders, fields and the choice for Copilot's tags and description. |
| `operations` | A record of each import batch: the files, their tags and descriptions, and the results. **Finish waiting files** uses it. |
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

**Update:** run the installer again. Or, by hand: select **Quit**, delete the Brand Kit Importer folder, then extract the new version in its place. Your sign-in, settings and import records are in the data folder, so they are kept.

**Remove:**

1. Select **Quit** on the page.
2. Delete the Brand Kit Importer folder and, if you used the installer, its shortcuts. The [Windows](https://github.com/alexusa75/Copilot/tree/master/BrandKit/Windows#remove-it), [Mac](https://github.com/alexusa75/Copilot/tree/master/BrandKit/macOS#remove-it) and [Linux](https://github.com/alexusa75/Copilot/tree/master/BrandKit/Linux#remove-it) pages show where they are.
3. Delete the data folder (see [What is kept on your computer](#what-is-kept-on-your-computer)). This removes the saved sign-in, settings and import records.

The files already imported stay in Brand Kit.

## Troubleshooting

| What you see | What to do |
|---|---|
| The installer stops | Its message says why and what to do. You can always install it by hand instead: see [Choose your download](#choose-your-download). |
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
| The import stops at an SVG file: "This file is an SVG: Brand Kit refuses SVG files that contain scripts..." | Brand Kit refused that SVG. Open it in a graphics app and save it again as a plain SVG (without scripts), or remove it from the folder. Then select **Import to Brand Kit** again: files already in the kit are skipped, and the files of the stopped batch are added. |
| Your description is missing after an import, or Copilot's tags and description are still there with **Use only mine** | Copilot had not finished writing its own yet. Wait a few minutes, then select **Finish waiting files**. |
| Tags or descriptions do not show in Brand Kit's **Edit details**, or it still shows Copilot's after **Use only mine** | Select **Refresh the Brand Kit index**, then reload Brand Kit in your browser. |
| `COPILOT_METADATA_NOT_REMOVED` | Brand Kit did not keep the removal of Copilot's tags or description for that file. Remove them in Brand Kit's **Edit details**, and tell the person who gave you Brand Kit Importer. |
| `UPLOAD_FAILED_IN_SERVICE` | Brand Kit could not store a file. This has been a temporary Brand Kit problem: try again later. Files already imported are skipped. |
| Errors about the network, certificates or a proxy | Brand Kit Importer connects to Microsoft directly from your computer. If your organization uses a proxy server, ask IT to set it up as described in [admin and security](admin-security.md#network-and-proxy). |
| `Port ... is already in use` | Start it without `--port`, or choose another port. |

If something else goes wrong, run `doctor` and send its output, together with the message shown on the page or in the Brand Kit Importer window, to the person who gave you Brand Kit Importer.
