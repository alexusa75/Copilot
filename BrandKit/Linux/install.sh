#!/usr/bin/env bash
# Installs Brand Kit Importer 0.3.0 for the current user of this Linux computer, or updates an earlier version to it.
#
# Run it in a terminal. This line downloads this file to your home folder, then runs it:
#   curl -fsSL --retry 3 -o ~/brandkit-setup.sh https://raw.githubusercontent.com/alexusa75/Copilot/master/BrandKit/Linux/install.sh && bash ~/brandkit-setup.sh
# or, on a computer without curl:
#   wget -qO ~/brandkit-setup.sh https://raw.githubusercontent.com/alexusa75/Copilot/master/BrandKit/Linux/install.sh && bash ~/brandkit-setup.sh
#
# It first lists everything it will install and asks before it changes anything. Then it:
#   1. downloads Brand Kit Importer for this computer (x64 or Arm64) from GitHub,
#   2. checks that the download is complete and unchanged (SHA-256),
#   3. installs it in your home folder, with an entry in the applications menu,
#   4. checks that it works on this computer.
# If they are missing, it also installs the libatomic library and Google Chrome with the system's package manager
# (apt or dnf). Only those need sudo. It needs no Node.js and no GitHub Copilot.
#
# Option: --yes installs without asking (for IT and unattended use).
# If this computer cannot download from GitHub, save this file and the package (brandkit-importer-0.3.0-linux-x64.tar.gz or
# brandkit-importer-0.3.0-linux-arm64.tar.gz) in one folder and run: bash install.sh

APP="Brand Kit Importer"
VERSION="0.3.0"
PAGE="https://github.com/alexusa75/Copilot/tree/master/BrandKit"
DOWNLOAD_FROM="https://github.com/alexusa75/Copilot/releases/download/brandkit-importer-v0.3.0"
CHROME_FROM="https://dl.google.com/linux/direct"
DATA="${XDG_DATA_HOME:-$HOME/.local/share}"
TARGET="$DATA/brandkit-importer"
MENU="$DATA/applications/brandkit-importer.desktop"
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
cleanup() { if [ -n "$WORK" ]; then rm -rf "$WORK"; fi; }

# Reads from the terminal, also when this script itself arrives through a pipe.
read_answer() {
  ANSWER=""
  if [ -t 0 ]; then IFS= read -r ANSWER
  elif (exec </dev/tty) 2>/dev/null; then IFS= read -r ANSWER </dev/tty
  else stop "There is no terminal to ask in. Nothing was changed. Run it in a terminal, or add --yes."
  fi
}
confirm() {
  [ "$ASSUME_YES" -eq 1 ] && return 0
  local attempt
  for attempt in 1 2 3; do
    printf '  %s Type y for yes or n for no, then press Enter: ' "$1"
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
  local file
  for file in /opt/google/chrome/chrome /usr/bin/google-chrome /usr/bin/google-chrome-stable; do
    if [ -x "$file" ]; then printf 'Google Chrome'; return 0; fi
  done
  for file in /opt/microsoft/msedge/msedge /usr/bin/microsoft-edge /usr/bin/microsoft-edge-stable; do
    if [ -x "$file" ]; then printf 'Microsoft Edge'; return 0; fi
  done
  return 1
}

has_library() { PATH="$PATH:/sbin:/usr/sbin" ldconfig -p 2>/dev/null | grep -q "$1"; }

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
      stop "$APP is running. Select Quit on its page (or close its terminal window), then run this setup again. Nothing was changed."
    fi
    attempt=$((attempt + 1))
    printf '\n'
    line "$APP is running. Select Quit on its page, or close its terminal window."
    printf '  Then press Enter here to continue, or type c to cancel: '
    read_answer
    case "$ANSWER" in [Cc]*) stop "You cancelled it. Nothing was changed." ;; esac
  done
}

download() {
  if command -v curl >/dev/null 2>&1; then curl -fL --proto '=https' --retry 3 --progress-bar -o "$2" "$1"
  else wget -q --show-progress --tries=3 -O "$2" "$1"; fi
}

as_root() { if [ "$(id -u)" -eq 0 ]; then "$@"; else sudo "$@"; fi; }

install_packages() {
  if [ "$MANAGER" = "apt" ]; then
    as_root apt-get update -qq
    as_root apt-get install -y "$@"
  else
    as_root dnf install -y "$@"
  fi
}

main() {
  while [ $# -gt 0 ]; do
    case "$1" in
      --yes) ASSUME_YES=1 ;;
      *) stop "Unknown option $1. The only option is --yes (install without asking). Nothing was changed." ;;
    esac
    shift
  done

  [ "$(uname -s)" = "Linux" ] || stop "This setup is for Linux. Nothing was changed."
  local kind file sha size disk chrome_deb chrome_rpm
  case "$(uname -m)" in
    x86_64)
      kind="x64"; file="brandkit-importer-0.3.0-linux-x64.tar.gz"; sha="8d12f55bd2e30e2a45a684cdd01be17760d0590eed9e4bb3f2524a335f3cea5d"; size="54"; disk="166"
      chrome_deb="google-chrome-stable_current_amd64.deb"; chrome_rpm="google-chrome-stable_current_x86_64.rpm" ;;
    aarch64|arm64)
      kind="Arm64"; file="brandkit-importer-0.3.0-linux-arm64.tar.gz"; sha="828874bff34d3a886f53fdc78bac046f8d6ab3f9a6d26265a5f494666efcb063"; size="53"; disk="167"
      chrome_deb="google-chrome-stable_current_arm64.deb"; chrome_rpm="google-chrome-stable_current_aarch64.rpm" ;;
    *) stop "$APP needs an x64 or Arm64 computer; this one is $(uname -m). Nothing was changed." ;;
  esac

  local libc minor
  libc=$(getconf GNU_LIBC_VERSION 2>/dev/null | cut -d ' ' -f 2)
  minor=$(printf '%s' "$libc" | cut -d . -f 2)
  if [ -z "$libc" ] || [ "${minor:-0}" -lt 28 ]; then
    stop "$APP needs a Linux system with glibc 2.28 or later (for example Ubuntu 20.04, Debian 10 or Red Hat Enterprise Linux 8, or later). Nothing was changed."
  fi

  MANAGER=""
  if command -v apt-get >/dev/null 2>&1; then MANAGER="apt"; elif command -v dnf >/dev/null 2>&1; then MANAGER="dnf"; fi

  local browser installed="" library="" chrome=""
  browser=$(find_browser)
  if ! has_library libatomic.so.1; then
    if [ "$MANAGER" = "apt" ]; then library="libatomic1"; else library="libatomic"; fi
  fi
  if [ -z "$browser" ]; then
    if [ "$MANAGER" = "apt" ]; then chrome="$chrome_deb"; else chrome="$chrome_rpm"; fi
  fi
  if [ -z "$MANAGER" ] && [ -n "$library$chrome" ]; then
    stop "This computer needs ${library:+the libatomic library }${library:+${chrome:+and }}${chrome:+Google Chrome }first, and this setup can install them only with apt or dnf. Nothing was changed. Install them with your system's package manager, then run this setup again."
  fi
  if [ -e "$TARGET" ]; then
    [ -f "$TARGET/app/dist/main.js" ] || stop "The folder $TARGET already holds something else. Nothing was changed."
    installed=$(sed -n 's/^ *"version": "\([^"]*\)".*/\1/p' "$TARGET/app/package.json" | head -n 1)
  fi

  printf '\n'
  if [ -t 1 ]; then printf '  \033[1m%s %s setup\033[0m\n' "$APP" "$VERSION"; else line "$APP $VERSION setup"; fi
  line "This computer: $(. /etc/os-release 2>/dev/null && printf '%s' "$PRETTY_NAME" || printf 'Linux'), $kind"
  line "A community tool, provided as is. It is not a Microsoft product."

  heading "WHAT WILL BE INSTALLED"
  local number=2
  line "1. $APP $VERSION for Linux ($kind)"
  line "     What it does   Imports images and icons from SharePoint into a Microsoft 365 Copilot Brand Kit"
  line "     Download       $size MB from GitHub (alexusa75/Copilot), checked with SHA-256"
  line "     Folder         $TARGET ($disk MB)"
  line "     It includes these, which stay in its folder and change nothing else on this computer:"
  line "       - Node.js 26.15.1 (Node.js project, MIT license): runs the app"
  line "       - playwright-core 1.65.2 (Microsoft, Apache 2.0 license): opens the Microsoft sign-in window"
  line "       - zod 4.6.7 (open source, MIT license): checks data"
  line "2. An entry for $APP in the applications menu"
  if [ -n "$library" ]; then
    number=$((number + 1))
    line "$number. $library (GNU, GPL with the GCC runtime exception), with $MANAGER and sudo"
    line "     What it does   A small system library that Node.js needs"
  fi
  if [ -n "$chrome" ]; then
    number=$((number + 1))
    line "$number. Google Chrome, because this computer has neither Google Chrome nor Microsoft Edge, with $MANAGER and sudo"
    line "     What it does   Shows the Microsoft sign-in window"
    line "     From           Google (dl.google.com), about 150 MB. It also adds Google's package source, for updates."
    line "                    By installing it you accept Google's terms: https://www.google.com/chrome/terms/"
  fi

  heading "ALREADY ON THIS COMPUTER"
  if [ -n "$browser" ]; then line "$browser, used for the Microsoft sign-in window. Nothing to install."; fi
  if [ -z "$library" ]; then line "The libatomic library, which Node.js needs. Nothing to install."; fi
  if [ -n "$installed" ]; then line "$APP $installed. It will be replaced; your sign-in, settings and import records are kept."; fi
  if [ -n "$library" ] && [ -z "$browser$installed" ]; then line "Nothing that $APP needs."; fi

  heading "NOT NEEDED"
  line "Node.js, GitHub Copilot or a GitHub account."
  printf '\n'
  if ! confirm "Install now?"; then line "Nothing was installed or changed."; exit 0; fi
  wait_until_stopped

  WORK=$(mktemp -d "${TMPDIR:-/tmp}/brandkit-setup.XXXXXX") || stop "A temporary folder could not be created. Nothing was changed."
  trap cleanup EXIT
  chmod 755 "$WORK"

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
  actual=$(sha256sum "$package" | cut -d ' ' -f 1)
  [ "$actual" = "$sha" ] || stop "$file is not the expected file, so it was not used and nothing was changed. Run this setup again. (Expected SHA-256 $sha, got $actual.)"

  line "[3/4] Installing..."
  mkdir -p "$WORK/new" "$DATA/applications" || stop "The folder $DATA could not be created. Nothing was changed."
  tar -xzf "$package" -C "$WORK/new" || stop "The package could not be extracted. Nothing was changed."
  if [ -e "$TARGET" ]; then mv "$TARGET" "$WORK/previous" || stop "The earlier version could not be replaced. Nothing was changed."; fi
  if ! mv "$WORK/new/$APP" "$TARGET"; then
    if [ -e "$WORK/previous" ]; then mv "$WORK/previous" "$TARGET"; fi
    stop "The app could not be moved to $DATA."
  fi
  printf '%s\n' "[Desktop Entry]" "Type=Application" "Name=$APP" \
    "Comment=Import images and icons from SharePoint into a Microsoft 365 Copilot Brand Kit" \
    "Exec=\"$TARGET/start.sh\"" "Terminal=true" "Categories=Graphics;Utility;" > "$MENU"
  if [ -n "$library" ]; then
    line "      Installing $library..."
    install_packages "$library" || line "      $library could not be installed automatically. Install it with your package manager."
  fi
  if [ -n "$chrome" ]; then
    line "      Installing Google Chrome..."
    { download "$CHROME_FROM/$chrome" "$WORK/$chrome" && install_packages "$WORK/$chrome"; } ||
      line "      Google Chrome could not be installed automatically. Install it from https://www.google.com/chrome/"
  fi

  line "[4/4] Checking that it works on this computer..."
  local ready=0
  "$TARGET/start.sh" doctor 2>&1 | sed 's/^/        /'
  [ "${PIPESTATUS[0]}" -eq 0 ] && ready=1

  printf '\n'
  if [ "$ready" -eq 1 ]; then line "Done. $APP $VERSION is installed."
  else line "$APP $VERSION is installed, but it is not ready yet: see the messages above."; fi
  line "Start it from:   the applications menu ($APP), or with $TARGET/start.sh"
  line "Guide and help:  $PAGE"
  [ "$ready" -eq 1 ] || exit 3
  if [ "$ASSUME_YES" -eq 0 ]; then
    printf '\n'
    if confirm "Start it now?"; then cleanup; exec "$TARGET/start.sh"; fi
  fi
  exit 0
}

main "$@"
