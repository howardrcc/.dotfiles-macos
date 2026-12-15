# Xcode Setup (macOS)

Xcode is needed for iOS/iPadOS code signing and device deployment (e.g. `~/workspace/the-golden-age` Godot 4 iPad exports).

## Why `xcodes` instead of Mac App Store / `mas`

- **Version pinning for macOS 15 (Sequoia):** macOS 15.7.3 supports up to **Xcode 26.3** (later Xcode 26.4+ / 27 releases require macOS 26 Tahoe). `mas` / App Store only offers the latest Xcode and fails on Sequoia.
- **Reliable multi-GB downloads:** `xcodes` (Homebrew `brews`) auto-detects `aria2` (Nix `packages.nix`) for multi-connection resumable downloads and supports `--experimental-unxip` for much faster `.xip` extraction.
- **Declarative tooling, explicit install:** Apple gates Xcode behind Apple ID authentication and a ~45–50 GB peak extraction footprint, so Nix/Homebrew manages the installer tools (`xcodes` + `aria2`) while `scripts/install-xcode.sh` runs the actual install on demand.

## Disk Space Budget

- **Peak during install:** ~45–50 GB (`.xip` archive + unpacked `.app`; archive is removed once unpacked)
- **Steady-state (device SDK only):** ~15–20 GB
- **Optional iOS Simulator runtime:** +~8 GB (only needed for Simulator runs; not needed for physical iPad deployment)

## Install Steps

> **Hardware Security Key (YubiKey) note:** The `xcodes` CLI cannot authenticate Apple IDs with hardware security keys. Use **Xcodes.app** (`"xcodes-app"` cask in `modules/darwin/homebrew.nix`), the GUI companion from the same `XcodesOrg` project, which supports WebAuthn/security keys, fast `aria2` downloads, and fast `unxip` extraction.

1. Rebuild nix-darwin to install `Xcodes.app` (plus `xcodes` CLI and `aria2`):

   ```bash
   update   # sudo darwin-rebuild switch --flake ~/.dotfiles
   ```

2. Open **Xcodes.app** (`/Applications/Xcodes.app`), sign in with your Apple ID + security key, and install **Xcode 26.3** (the latest Xcode 26 release compatible with macOS 15.7.3 Sequoia; avoid 26.4+ / 27 until you upgrade to macOS 26 Tahoe).

3. Select it in Xcodes.app (or run post-install initialization):

   ```bash
   ~/.dotfiles/scripts/install-xcode.sh --post-install
   # Or add --with-ios-sim if you also want the iOS Simulator runtime
   ```

4. Verify:

   ```bash
   xcode-select -p       # should point to /Applications/Xcode-26.3.0.app/Contents/Developer (or Xcode.app)
   xcodebuild -version
   ```

## Godot iPad Export Follow-up (`~/workspace/the-golden-age`)

- In Godot Editor: **Editor → Manage Export Templates** and install the templates matching your Godot version.
- In Xcode: **Settings → Accounts**, sign in with your Apple ID / Developer team, then open the exported `.xcodeproj` to configure signing on your iPad.
- Periodically reclaim Xcode caches (`DerivedData`, `Archives`, `DeviceSupport`, `CoreSimulator`) with `~/.dotfiles/scripts/disk-cleanup.sh`.
