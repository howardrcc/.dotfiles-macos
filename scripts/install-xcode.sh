#!/usr/bin/env bash
# Install and initialize Xcode via `xcodes` + `aria2`.
#
# Prerequisites:
#   Run `update` (`sudo darwin-rebuild switch --flake ~/.dotfiles`) first so
#   `xcodes` (Homebrew) and `aria2c` (Nix) are installed.
#
# Usage:
#   scripts/install-xcode.sh                  # installs recommended version for this macOS
#   scripts/install-xcode.sh --post-install   # skip download (after installing via Xcodes.app); accept license & runFirstLaunch
#   scripts/install-xcode.sh 26.3             # installs a specific Xcode version
#   scripts/install-xcode.sh --list           # list available Xcode releases
#   scripts/install-xcode.sh --dry-run [ver]  # show commands without running them
#   scripts/install-xcode.sh --with-ios-sim   # also download the iOS Simulator runtime (~8 GB)
#   scripts/install-xcode.sh --force          # bypass the 45 GB free-space safety check

set -euo pipefail

MIN_FREE_GB=45
DRY_RUN=false
FORCE=false
LIST_ONLY=false
POST_INSTALL_ONLY=false
WITH_IOS_SIM=false
TARGET_VERSION=""

for arg in "$@"; do
  case "$arg" in
    --dry-run)      DRY_RUN=true ;;
    --force)        FORCE=true ;;
    --list)         LIST_ONLY=true ;;
    --post-install) POST_INSTALL_ONLY=true ;;
    --with-ios-sim) WITH_IOS_SIM=true ;;
    -h|--help)
      sed -n '2,15p' "$0" | sed 's/^# \{0,1\}//'
      exit 0
      ;;
    -*)
      echo "Unknown option: $arg" >&2
      exit 1
      ;;
    *)
      TARGET_VERSION="$arg"
      ;;
  esac
done

# Ensure Homebrew + Nix bins are on PATH even in non-login shells
export PATH="/run/current-system/sw/bin:/opt/homebrew/bin:$PATH"

if ! command -v xcodes >/dev/null 2>&1; then
  echo "Error: 'xcodes' not found on PATH." >&2
  echo "Run: sudo darwin-rebuild switch --flake ~/.dotfiles" >&2
  exit 1
fi

if $LIST_ONLY; then
  exec xcodes list
fi

macos_ver=$(sw_vers -productVersion)
macos_major=${macos_ver%%.*}

# Determine default Xcode version based on macOS release
if [[ -z "$TARGET_VERSION" ]]; then
  if [[ "$macos_major" -le 15 ]]; then
    # macOS 15.6+ (Sequoia) supports up to Xcode 26.3; 26.4+ requires macOS 26 (Tahoe)
    TARGET_VERSION="26.3"
  else
    TARGET_VERSION="--latest"
  fi
fi

# Free disk space check (GiB)
free_kb=$(df -k / | awk 'NR==2 {print $4}')
free_gb=$((free_kb / 1024 / 1024))

echo "macOS version:    $macos_ver"
echo "Target Xcode:     $TARGET_VERSION"
echo "Free disk space:  ~${free_gb} GiB (recommended minimum: ${MIN_FREE_GB} GiB)"
if command -v aria2c >/dev/null 2>&1; then
  echo "Downloader:       aria2c ($(command -v aria2c))"
else
  echo "Downloader:       URLSession (aria2c not found; run darwin-rebuild for faster downloads)"
fi
echo

if [[ "$macos_major" -le 15 && "$TARGET_VERSION" == "--latest" ]]; then
  echo "Warning: macOS $macos_ver (Sequoia) cannot run Xcode 26.4+ / 27." >&2
  echo "Consider passing '26.3' explicitly instead of '--latest'." >&2
  echo
fi

if ! $POST_INSTALL_ONLY && ! $FORCE && [[ "$free_gb" -lt "$MIN_FREE_GB" ]]; then
  echo "Error: Only ~${free_gb} GiB free; Xcode download + extraction peaks at ~45-50 GiB." >&2
  echo "Free space first (see scripts/disk-cleanup.sh) or re-run with --force." >&2
  exit 1
fi

run() {
  echo "+ $*"
  if ! $DRY_RUN; then
    "$@"
  fi
}

if $POST_INSTALL_ONLY; then
  xcode_app=$(ls -d /Applications/Xcode*.app 2>/dev/null | head -n 1 || true)
  if [[ -z "$xcode_app" ]]; then
    echo "Error: No /Applications/Xcode*.app found. Install Xcode via Xcodes.app first." >&2
    exit 1
  fi
  echo "Found Xcode: $xcode_app"
  run sudo xcode-select -s "$xcode_app/Contents/Developer"
else
  echo "Step 1/3: Download, unpack, and select Xcode (prompts for Apple ID if needed)"
  echo "Note: Apple IDs with hardware security keys (YubiKey) must install via Xcodes.app,"
  echo "      then run this script with --post-install."
  if [[ "$TARGET_VERSION" == "--latest" ]]; then
    run xcodes install --latest --experimental-unxip --select
  else
    run xcodes install "$TARGET_VERSION" --experimental-unxip --select
  fi
fi

echo
echo "Step 2/3: Accept Xcode license and run first-launch setup"
run sudo xcodebuild -license accept
run xcodebuild -runFirstLaunch

if $WITH_IOS_SIM; then
  echo
  echo "Step 3/3: Download iOS Simulator runtime (~8 GB)"
  run xcodebuild -downloadPlatform iOS
else
  echo
  echo "Step 3/3: Skipping iOS Simulator runtime (pass --with-ios-sim if needed)."
  echo "          Godot iOS device export uses Xcode's bundled iOS SDK."
fi

echo
if ! $DRY_RUN; then
  echo "Verification:"
  xcode-select -p
  xcodebuild -version
else
  echo "(dry-run complete — no changes made)"
fi
