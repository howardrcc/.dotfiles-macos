{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    # Core CLI
    coreutils
    curl
    wget
    aria2 # Fast multi-connection downloader (auto-detected by `xcodes` for Xcode downloads)
    ripgrep
    fd
    eza
    jq
    yq
    tree
    btop
    tmux
    jdk21
    # Dev tools
    neovim
    lazygit
    gh
    (azure-cli.withExtensions [ azure-cli-extensions.azure-devops ])
    # .NET SDKs 8 LTS + 10 combined into one `dotnet` (separate dotnet-sdk_*
    # packages collide on bin/dotnet — combinePackages is the supported way
    # to expose multiple SDKs to a single runtime).
    (with dotnetCorePackages; combinePackages [ sdk_8_0 sdk_10_0 ])
    # delta (git diff pager) managed via programs.delta in home/git.nix
    python312
    # Scripting (used by SketchyBar Lua config)
    lua5_4
    luarocks

    # Document conversion (R Markdown / R CMD check vignette builds)
    pandoc

    # Sync
    syncthing

    # Nix tools
    nil # Nix LSP
    nixfmt # (was nixfmt-rfc-style, now the same package)
    nix-tree

    # macOS media helpers (used by SketchyBar plugins)
    nowplaying-cli
    switchaudio-osx

    # Container runtime — Colima is a lightweight Docker daemon for macOS
    # that doesn't need Docker Desktop. Bundle the docker CLI + buildx +
    # compose plugins so `docker` / `docker compose` / `docker buildx` work
    # against Colima's socket out of the box.
    # Start once per session: `colima start --cpu 4 --memory 8 --arch aarch64`
    # See ~/workspace/dwhr/docs/DOCKER.md for usage.
    colima
    docker-client
    docker-buildx
    docker-compose

    #sd card tools
#    fio
  ];
}
