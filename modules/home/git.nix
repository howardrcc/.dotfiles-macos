{ ... }:

{
  programs.git = {
    enable = true;
    lfs.enable = true; # installs git-lfs and writes the filter.lfs.* config
    ignores = [ "**/.claude/settings.local.json" ];
    settings = {
      user.name = "Howard Ching Chung";
      user.email = "howardchingchung@protonmail.com";
      init.defaultBranch = "main";
      pull.rebase = true;
      push.autoSetupRemote = true;
      core.editor = "nvim";
    };
  };

  programs.delta = {
    enable = true;
    enableGitIntegration = true;
  };
}
