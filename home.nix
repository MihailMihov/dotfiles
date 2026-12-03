{ config, ... }:
{
  home.stateVersion = "26.11";

  home.file.iCloud.source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/Library/Mobile Documents/com~apple~CloudDocs";

  xdg.configFile.nvim.source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/repos/config/nvim";

  programs.zsh = {
    enable = true;
    history = {
      size = 1000000000;
      save = 1000000000;
    };
    profileExtra = ''
      eval "$(/opt/homebrew/bin/brew shellenv zsh)"
    '';
  };

  programs.fzf.enable = true;

  programs.jujutsu.enable = true;

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  programs.tmux = {
    enable = true;
    keyMode = "vi";
    terminal = "tmux-256color";
    clock24 = true;
  };

  programs.claude-code = {
    enable = true;
    settings = {
      attribution = {
        commit = "";
        pr = "";
      };
      env.CLAUDE_CODE_EXPERIMENTAL_CODE_MODE = "1";
    };
  };
}
