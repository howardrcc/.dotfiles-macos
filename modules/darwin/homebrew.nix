{ ... }:

{
  homebrew = {
    enable = true;
    onActivation = {
      autoUpdate = true;
      # brew bundle --cleanup removed in Homebrew 5.2+ — cleanup manually with `brew bundle cleanup --force`
      cleanup = "none";
      upgrade = true;
    };

    taps = [
      "felixkratz/formulae" # sketchybar + borders
      "nikitabobko/tap" # aerospace
      "shaunsingh/sfmono-nerd-font-ligaturized" # font-sf-mono-nerd-font-ligaturized
      "manaflow-ai/cmux"
      "stripe/stripe-cli" # stripe
  ];

    brews = [
      "felixkratz/formulae/sketchybar" # Not in nixpkgs
      "felixkratz/formulae/borders" # JankyBorders window borders — not in nixpkgs
      "lua" # Required by sketchybar launchd service (Nix lua not in launchd PATH)
      "unixodbc" # ODBC headers/libs for the `odbc` R package (~/workspace/dwhr)
      "stripe/stripe-cli/stripe" # Stripe CLI via official tap
      "xcodes" # Xcode version manager (Homebrew has 2.2.x vs older nixpkgs 1.6.x; avoids mas App Store ceiling on Sequoia)
    ];


casks = [
      # Window management
      "nikitabobko/tap/aerospace"

      # Terminal
      "ghostty"
      "manaflow-ai/cmux/cmux"

      #misc
      "prismlauncher" # Minecraft launcher; replaces MultiMC (disabled in Homebrew since 2026-09-01)
      "temurin@25" # Eclipse Temurin JDK 25 for Minecraft/Prism Launcher — installs to /Library/Java/JavaVirtualMachines so Prism auto-detects it (Nix store path would change per-update and break the launcher's pinned Java home)
      # Browsers
      "firefox"
      "zen"
      "google-chrome"

      # Editors / Dev
      "t3-code"
      "visual-studio-code"
      "antigravity"
      "codex"
      "r-app" # CRAN binary R 4.4+ for ~/workspace/dwhr development (CRAN-target package)
      "xcodes-app" # Xcodes GUI — required for Apple IDs with hardware security keys (YubiKey)

      # Game dev / 3D
      "godot" # Godot 4 (GDScript) for ~/workspace/the-golden-age; nixpkgs godot_4 is Linux-only
      "blender" # 3D creation suite (official macOS Metal build)

      # Productivity
      "raycast"
      "obsidian"
      "bitwarden"
      "proton-drive" # Cloud storage & backup sync client
      #"1password"
      #"1password-cli"

      # Communication
      "microsoft-outlook"
      "proton-mail" # aerospace.toml already routes ch.protonmail.desktop to 5qmail

      # Media
      "spotify"
      "moonlight" # Game streaming client (GameStream/Sunshine) — v6.1.0

      # Input / System utilities
      "karabiner-elements"

      # Fonts (not available in nixpkgs; sketchybar-app-font is in fonts.nix)
      "font-sf-mono"
      "font-sf-mono-nerd-font-ligaturized"
      "font-sf-pro"
      "sf-symbols"
      "font-meslo-lg-nerd-font"
    ];
  };
}
