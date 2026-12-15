# Handoff — 2026-11-22: add git-lfs and Godot

**Why:** the new game project `~/workspace/the-golden-age` (Godot 4, iPad first) needs the Godot editor and headless CLI, and git-lfs for art and audio assets. Neither is installed yet (`godot` and `git lfs` are both missing).

## Changes

1. **git-lfs** — Home Manager, in `modules/home/git.nix`:

   ```nix
   programs.git = {
     # ...
     lfs.enable = true;   # installs git-lfs and writes the filter.lfs.* config
   };
   ```

   Don't also add it to `packages.nix`.

2. **Godot 4** — Homebrew cask, in `modules/darwin/homebrew.nix` under `casks`:

   ```nix
   # Game dev
   "godot"
   ```

   Use the cask, not nixpkgs: nixpkgs' `godot_4` targets Linux only. The cask is the official universal build (it runs natively on Apple Silicon). Use plain `godot`, not `godot-mono`: the project uses GDScript, not C#.

3. Rebuild: `sudo darwin-rebuild switch --flake ~/.dotfiles`

## Verify

```bash
git lfs version
godot --version                      # if not on PATH, use the full path below
/Applications/Godot.app/Contents/MacOS/Godot --headless --version
```

If the cask doesn't put `godot` on PATH, add an alias in `modules/home/shell.nix`:
`godot = "/Applications/Godot.app/Contents/MacOS/Godot";`

## Later (not part of this change)

- iOS export also needs Xcode and the Godot iOS export templates (installed from the Godot editor).
- On the Linux workstation, Godot can come from nixpkgs (`godot_4`).
