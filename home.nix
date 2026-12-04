{
  config,
  pkgs,
  inputs,
  ...
}:
{
  imports = [
    inputs.nix-wrapper-modules.homeModules.neovim
    inputs.moodle-sync.homeModules.default
  ];

  home.stateVersion = "26.11";

  home.file.iCloud.source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/Library/Mobile Documents/com~apple~CloudDocs";

  xdg.configFile.nvim.source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/repos/config/nvim";

  home.packages = with pkgs; [
    lima
    openconnect
  ];

  wrappers.neovim = {
    enable = true;
    package = inputs.neovim-nightly-overlay.packages.${pkgs.stdenv.hostPlatform.system}.default;
    specs.treesitter = [ (pkgs.vimPlugins.nvim-treesitter.withPlugins (p: [ p.haskell ])) ];
    runtimePkgs = [ pkgs.lua-language-server ];
  };

  programs.zsh = {
    enable = true;
    history = {
      size = 1000000000;
      save = 1000000000;
    };
  };

  programs.git = {
    enable = true;
    settings.user = {
      name = "Mihail Mihov";
      email = "mihovmihailp@gmail.com";
    };
  };

  programs.jujutsu = {
    enable = true;
    settings.user = {
      name = "Mihail Mihov";
      email = "mihovmihailp@gmail.com";
    };
  };

  programs.gh.enable = true;

  programs.fzf.enable = true;

  programs.ripgrep.enable = true;

  programs.fd.enable = true;

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  programs.ghostty = {
    enable = true;
    package = null;
    settings.window-inherit-working-directory = false;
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

  programs.opencode = {
    enable = true;
    settings = {
      model = "lily/Qwen3.8-Flash-Next";
      small_model = "lily/Qwen3.8-Flash-Next";
      compaction.auto = true;
      provider.lily = {
        npm = "@ai-sdk/openai-compatible";
        name = "Lily (local)";
        options = {
          baseURL = "http://127.0.0.1:8000/v1";
          apiKey = "local";
          setCacheKey = true;
          timeout = 1200000;
          headerTimeout = 300000;
          chunkTimeout = 300000;
        };
        models."Qwen3.8-Flash-Next" = {
          name = "Qwen3.8 Flash Next (Lily local)";
          tool_call = true;
          interleaved.field = "reasoning_content";
          modalities = {
            input = [
              "text"
              "image"
            ];
            output = [ "text" ];
          };
          limit = {
            context = 262144;
            output = 32768;
          };
        };
      };
    };
  };

  services.moodle-sync = {
    enable = true;
    settings = {
      site = "https://moodle.epfl.ch";
      root = "~/Library/Mobile Documents/com~apple~CloudDocs/uni/epfl";
      max_file_mb = 200;
      skip = [
        "CS-455"
        "CS-550"
        "COM-401"
        "COM-407"
        "github.com/LPD-EPFL/CS451-2020-project"
      ];
      hooks = [
        [
          pkgs.python3.interpreter
          "${./moodle-sync/pocs.py}"
        ]
      ];
    };
  };
}
