# Brand Kit Importer for Linux

For x64 and Arm64 computers with a desktop and glibc 2.28 or later, for example Ubuntu 20.04, Debian 10, Fedora or Red Hat Enterprise Linux 8, or later. [Back to the main page](../README.md)

## Install it

1. Open a terminal, paste this line and press Enter:

   ```sh
   bash -c "$(curl -fsSL --retry 3 https://raw.githubusercontent.com/alexusa75/Copilot/master/BrandKit/Linux/install.sh)"
   ```

   If the computer does not have curl, use this line instead:

   ```sh
   bash -c "$(wget -qO- https://raw.githubusercontent.com/alexusa75/Copilot/master/BrandKit/Linux/install.sh)"
   ```

2. Read what will be installed, type `y` and press Enter. When it is done, it offers to start the app.

The line downloads and runs [install.sh](install.sh), which you can read here first.

### What it installs

| What | When | How |
|---|---|---|
| Brand Kit Importer 0.2.3, with Node.js 26.15.1, playwright-core 1.65.2 and zod 4.6.7 in its own folder | Always | In your home folder, without sudo |
| An entry in the applications menu | Always | In your home folder, without sudo |
| `libatomic1` or `libatomic`, a small library that Node.js needs | If it is missing | With apt or dnf, and sudo |
| Google Chrome, for the Microsoft sign-in window | If the computer has neither Google Chrome nor Microsoft Edge | From Google, with apt or dnf, and sudo |

The installer shows this list for your computer, with versions and sizes, before it starts. On systems without apt or dnf, install the library and the browser yourself first.

## Start it

Open **Brand Kit Importer** from the applications menu, or run `~/.local/share/brandkit-importer/start.sh`. The page opens in your web browser. Keep the terminal window open while you work. When you are done, select **Quit** on the page.

## Where everything is

| What | Where |
|---|---|
| The app | `~/.local/share/brandkit-importer` |
| The menu entry | `~/.local/share/applications/brandkit-importer.desktop` |
| Your sign-in, settings and import records | `~/.local/state/BrandKitImporter` |

## Remove it

Select **Quit** on the page, then run:

```sh
rm -r ~/.local/share/brandkit-importer ~/.local/share/applications/brandkit-importer.desktop
```

To also remove your sign-in, settings and import records:

```sh
rm -r ~/.local/state/BrandKitImporter
```

The library and the browser stay installed, because other programs can use them.

## For IT

- To install without questions, for the user who runs it:

  ```sh
  curl -fsSLO --retry 3 https://raw.githubusercontent.com/alexusa75/Copilot/master/BrandKit/Linux/install.sh
  bash install.sh --yes
  ```

  It returns 0 when the app is installed and ready, 2 when it stopped, and 3 when the app is installed but its check found a problem.
- On computers that cannot download from GitHub, put `brandkit-importer-0.2.3-linux-x64.tar.gz` or `brandkit-importer-0.2.3-linux-arm64.tar.gz` in the same folder as `install.sh`. It uses that file, after checking it, instead of downloading.
- The [admin and security page](../docs/admin-security.md) covers proxies, network addresses and settings.
