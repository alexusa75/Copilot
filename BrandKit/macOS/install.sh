#!/bin/bash
# Installs Brand Kit Importer 0.3.0 for the current user of this Mac, or updates an earlier version to it.
#
# Run it in Terminal. This line downloads this file to your home folder, then runs it:
#   curl -fsSL --retry 3 -o ~/brandkit-setup.sh https://raw.githubusercontent.com/alexusa75/Copilot/master/BrandKit/macOS/install.sh && bash ~/brandkit-setup.sh
#
# It first lists everything it will install and asks before it changes anything. Then it:
#   1. downloads Brand Kit Importer for this Mac (Apple silicon or Intel) from GitHub,
#   2. checks that the download is complete and unchanged (SHA-256),
#   3. installs it in the Applications folder of your home folder,
#   4. checks that it works on this Mac.
# If the Mac has neither Google Chrome nor Microsoft Edge, it also installs Google Chrome.
# It needs no administrator rights, no Node.js and no GitHub Copilot.
#
# Option: --yes installs without asking (for IT and unattended use).
# If this Mac cannot download from GitHub, save this file and the package (brandkit-importer-0.3.0-macos-arm64.tar.gz or
# brandkit-importer-0.3.0-macos-x64.tar.gz) in one folder and run: /bin/bash install.sh
#
# Written for the bash 3.2 that comes with macOS.

APP="Brand Kit Importer"
VERSION="0.3.0"
PAGE="https://github.com/alexusa75/Copilot/tree/master/BrandKit"
DOWNLOAD_FROM="https://github.com/alexusa75/Copilot/releases/download/brandkit-importer-v0.3.0"
CHROME_URL="https://dl.google.com/chrome/mac/universal/stable/GGRO/googlechrome.dmg"
TARGET="$HOME/Applications/$APP"
LAUNCHER="$HOME/Applications/$APP.app"
ASSUME_YES=0
WORK=""
ANSWER=""

line() { printf '  %s\n' "$*"; }
heading() { if [ -t 1 ]; then printf '\n  \033[1m%s\033[0m\n' "$*"; else printf '\n  %s\n' "$*"; fi; }
stop() {
  printf '\n  The setup stopped. %s\n' "$*" >&2
  printf '  You can also install it by hand: %s#download-by-hand\n' "$PAGE" >&2
  exit 2
}
cleanup() {
  [ -n "$WORK" ] || return 0
  if [ -d "$WORK/chrome" ]; then hdiutil detach -quiet "$WORK/chrome" >/dev/null 2>&1; fi
  rm -rf "$WORK"
}

# Reads from the terminal, also when this script itself arrives through a pipe.
read_answer() {
  ANSWER=""
  if [ -t 0 ]; then IFS= read -r ANSWER
  elif (exec </dev/tty) 2>/dev/null; then IFS= read -r ANSWER </dev/tty
  else stop "There is no terminal to ask in. Nothing was changed. Run it in Terminal, or add --yes."
  fi
}
confirm() {
  [ "$ASSUME_YES" -eq 1 ] && return 0
  local attempt
  for attempt in 1 2 3; do
    printf '  %s Type y for yes or n for no, then press Return: ' "$1"
    read_answer
    case "$ANSWER" in
      [Yy]*) return 0 ;;
      [Nn]*) return 1 ;;
    esac
  done
  return 1
}

# Looks where Brand Kit Importer itself looks for a browser.
find_browser() {
  local folder name
  for name in "Google Chrome" "Microsoft Edge"; do
    for folder in "/Applications" "$HOME/Applications"; do
      if [ -x "$folder/$name.app/Contents/MacOS/$name" ]; then
        printf '%s %s' "$name" "$(defaults read "$folder/$name.app/Contents/Info" CFBundleShortVersionString 2>/dev/null)"
        return 0
      fi
    done
  done
  return 1
}

# Right after Quit, the app needs a moment to close.
is_running() {
  for _ in 1 2 3 4 5; do
    pgrep -f "$TARGET/runtime/bin/node" >/dev/null 2>&1 || return 1
    sleep 1
  done
  return 0
}

wait_until_stopped() {
  local attempt=0
  while is_running; do
    if [ "$ASSUME_YES" -eq 1 ] || [ "$attempt" -ge 10 ]; then
      stop "$APP is running. Select Quit on its page (or close its Terminal window), then run this setup again. Nothing was changed."
    fi
    attempt=$((attempt + 1))
    printf '\n'
    line "$APP is running. Select Quit on its page, or close its Terminal window."
    printf '  Then press Return here to continue, or type c to cancel: '
    read_answer
    case "$ANSWER" in [Cc]*) stop "You cancelled it. Nothing was changed." ;; esac
  done
}

download() { curl -fL --proto '=https' --retry 3 --progress-bar -o "$2" "$1"; }

# Google Chrome from Google, checked to be signed by Google. Needs no administrator password.
install_chrome() {
  local place="/Applications" mounted="$WORK/chrome"
  [ -w "$place" ] || place="$HOME/Applications"
  download "$CHROME_URL" "$WORK/googlechrome.dmg" || return 1
  mkdir -p "$mounted" "$place" || return 1
  hdiutil attach -quiet -nobrowse -readonly -mountpoint "$mounted" "$WORK/googlechrome.dmg" || return 1
  if codesign --verify -R='anchor apple generic and certificate leaf[subject.OU] = "EQHXZ8M8AV"' "$mounted/Google Chrome.app" 2>/dev/null; then
    ditto "$mounted/Google Chrome.app" "$place/Google Chrome.app"
  else
    line "      The Google Chrome download is not signed by Google, so it was not used."
  fi
  hdiutil detach -quiet "$mounted" && rmdir "$mounted"
  find_browser >/dev/null
}

main() {
  while [ $# -gt 0 ]; do
    case "$1" in
      --yes) ASSUME_YES=1 ;;
      *) stop "Unknown option $1. The only option is --yes (install without asking). Nothing was changed." ;;
    esac
    shift
  done

  [ "$(uname -s)" = "Darwin" ] || stop "This setup is for a Mac. Nothing was changed."
  local os major minor
  os=$(sw_vers -productVersion)
  major=$(printf '%s' "$os" | cut -d . -f 1)
  minor=$(printf '%s.0' "$os" | cut -d . -f 2)
  if [ "$major" -lt 13 ] || { [ "$major" -eq 13 ] && [ "$minor" -lt 5 ]; }; then
    stop "$APP needs macOS 13.5 or later, and this Mac has macOS $os. Nothing was changed."
  fi

  # Apple silicon also reports an Intel processor to programs that run under Rosetta, so this asks the hardware.
  local kind file sha size disk
  if [ "$(sysctl -in hw.optional.arm64 2>/dev/null)" = "1" ]; then
    kind="Apple silicon"; file="brandkit-importer-0.3.0-macos-arm64.tar.gz"; sha="9a690db6efefeaa0ea15378f48ab0af27b6f6edd2f64b203170bf843a74a4ec9"; size="48"; disk="161"
  else
    kind="Intel"; file="brandkit-importer-0.3.0-macos-x64.tar.gz"; sha="2ebc8f6370228f7b36364054d2cb8682410c02866bfae8a7a58839d7700d2491"; size="49"; disk="163"
  fi

  local browser installed=""
  browser=$(find_browser)
  if [ -e "$TARGET" ]; then
    [ -f "$TARGET/app/dist/main.js" ] || stop "The folder $TARGET already holds something else. Nothing was changed."
    installed=$(sed -n 's/^ *"version": "\([^"]*\)".*/\1/p' "$TARGET/app/package.json" | head -n 1)
  fi

  printf '\n'
  if [ -t 1 ]; then printf '  \033[1m%s %s setup\033[0m\n' "$APP" "$VERSION"; else line "$APP $VERSION setup"; fi
  line "This Mac: macOS $os, $kind"
  line "A community tool, provided as is. It is not a Microsoft product."

  heading "WHAT WILL BE INSTALLED"
  line "1. $APP $VERSION for Mac ($kind)"
  line "     What it does   Imports images and icons from SharePoint into a Microsoft 365 Copilot Brand Kit"
  line "     Download       $size MB from GitHub (alexusa75/Copilot), checked with SHA-256"
  line "     Folder         $TARGET ($disk MB)"
  line "     It includes these, which stay in its folder and change nothing else on this Mac:"
  line "       - Node.js 26.15.1 (Node.js project, MIT license): runs the app"
  line "       - playwright-core 1.65.2 (Microsoft, Apache 2.0 license): opens the Microsoft sign-in window"
  line "       - zod 4.6.7 (open source, MIT license): checks data"
  line "2. The app icon \"$APP\" in the same Applications folder, which starts it"
  if [ -z "$browser" ]; then
    line "3. Google Chrome, because this Mac has neither Google Chrome nor Microsoft Edge"
    line "     What it does   Shows the Microsoft sign-in window"
    line "     From           Google (dl.google.com), about 280 MB, checked to be signed by Google"
    line "                    By installing it you accept Google's terms: https://www.google.com/chrome/terms/"
  fi

  heading "ALREADY ON THIS MAC"
  if [ -n "$browser" ]; then line "$browser, used for the Microsoft sign-in window. Nothing to install."; fi
  if [ -n "$installed" ]; then line "$APP $installed. It will be replaced; your sign-in, settings and import records are kept."; fi
  if [ -z "$browser$installed" ]; then line "Nothing that $APP needs."; fi

  heading "NOT NEEDED"
  line "Administrator rights, Node.js, GitHub Copilot or a GitHub account."
  printf '\n'
  if ! confirm "Install now?"; then line "Nothing was installed or changed."; exit 0; fi
  wait_until_stopped

  WORK=$(mktemp -d "${TMPDIR:-/tmp}/brandkit-setup.XXXXXX") || stop "A temporary folder could not be created. Nothing was changed."
  trap cleanup EXIT

  printf '\n'
  local here package actual
  here=$(cd "$(dirname "$0")" 2>/dev/null && pwd)
  if [ -f "$here/$file" ]; then
    package="$here/$file"
    line "[1/4] Using $file from this folder."
  else
    package="$WORK/$file"
    line "[1/4] Downloading $file ($size MB)..."
    download "$DOWNLOAD_FROM/$file" "$package" || stop "The download did not work. Nothing was changed. Check the internet connection and try again. If your network needs a proxy server, set the https_proxy variable first."
  fi

  line "[2/4] Checking that the download is complete and unchanged (SHA-256)..."
  actual=$(shasum -a 256 "$package" | cut -d ' ' -f 1)
  [ "$actual" = "$sha" ] || stop "$file is not the expected file, so it was not used and nothing was changed. Run this setup again. (Expected SHA-256 $sha, got $actual.)"

  line "[3/4] Installing..."
  mkdir -p "$WORK/new" "$HOME/Applications" || stop "The folder $HOME/Applications could not be created. Nothing was changed."
  tar -xzf "$package" -C "$WORK/new" || stop "The package could not be extracted. Nothing was changed."
  # Only a package that was downloaded with a web browser and saved next to this file carries a mark that makes macOS
  # block the app. Its checksum is the expected one and you agreed to install it, so the mark is removed from these
  # files only.
  if xattr -p com.apple.quarantine "$package" >/dev/null 2>&1; then xattr -dr com.apple.quarantine "$WORK/new" 2>/dev/null; fi
  if [ -e "$TARGET" ]; then mv "$TARGET" "$WORK/previous" || stop "The earlier version could not be replaced. Nothing was changed."; fi
  if ! mv "$WORK/new/$APP" "$TARGET"; then
    if [ -e "$WORK/previous" ]; then mv "$WORK/previous" "$TARGET"; fi
    stop "The app could not be moved to $HOME/Applications."
  fi
  # A small app that opens the Start file in Terminal, so it can be found with Spotlight and in Finder.
  if osacompile -o "$WORK/$APP.app" -e "do shell script \"/usr/bin/open \" & quoted form of \"$TARGET/Start $APP.command\"" >/dev/null 2>&1; then
    rm -rf "$LAUNCHER"
    mv "$WORK/$APP.app" "$LAUNCHER"
  fi
  if [ -z "$browser" ]; then
    line "      Installing Google Chrome..."
    install_chrome || line "      Google Chrome could not be installed automatically. Install it from https://www.google.com/chrome/"
  fi

  line "[4/4] Checking that it works on this Mac..."
  local ready=0
  "$TARGET/Start $APP.command" doctor 2>&1 | sed 's/^/        /'
  [ "${PIPESTATUS[0]}" -eq 0 ] && ready=1

  printf '\n'
  if [ "$ready" -eq 1 ]; then line "Done. $APP $VERSION is installed."
  else line "$APP $VERSION is installed, but it is not ready yet: see the messages above."; fi
  if [ -d "$LAUNCHER" ]; then line "Start it with:   Spotlight (press Command and Space, type $APP, press Return)"
  else line "Start it with:   $TARGET/Start $APP.command"; fi
  line "Guide and help:  $PAGE"
  [ "$ready" -eq 1 ] || exit 3
  if [ "$ASSUME_YES" -eq 0 ]; then
    printf '\n'
    if confirm "Start it now?"; then open "$TARGET/Start $APP.command"; fi
  fi
  exit 0
}

main "$@"
