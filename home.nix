{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
let
  localModels = { };

  llamaSwapConfig = (pkgs.formats.yaml { }).generate "llama-swap.yaml" {
    models = builtins.mapAttrs (_: m: {
      inherit (m) cmd;
    }) localModels;
  };
in
{
  imports = [
    inputs.moodle-sync.homeModules.default
  ];

  home.stateVersion = "26.11";

  home.file.iCloud.source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/Library/Mobile Documents/com~apple~CloudDocs";

  home.packages = with pkgs; [
    google-cloud-sdk
    gws
    lima
    tree
    openconnect
  ];

  launchd.agents.llama-swap = {
    enable = true;
    config = {
      ProgramArguments = [
        (lib.getExe pkgs.llama-swap)
        "--config"
        "${llamaSwapConfig}"
        "--listen"
        "127.0.0.1:8000"
      ];
      RunAtLoad = true;
      KeepAlive = true;
      StandardOutPath = "${config.home.homeDirectory}/Library/Logs/llama-swap.log";
      StandardErrorPath = "${config.home.homeDirectory}/Library/Logs/llama-swap.log";
    };
  };

  wrappers.neovim = {
    enable = true;
    settings.config_directory = "${config.home.homeDirectory}/repos/config/nvim";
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
    focusEvents = true;
    historyLimit = 100000;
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

  programs.codex.enable = true;

  programs.antigravity-cli = {
    enable = true;
  };

  programs.opencode = {
    enable = true;
    settings = {
      websearch.provider = "exa";
      provider.lily = {
        npm = "@ai-sdk/openai-compatible";
        name = "Local models";
        options = {
          baseURL = "http://127.0.0.1:8000/v1";
          apiKey = "local";
          setCacheKey = true;
          timeout = 1200000;
          headerTimeout = 300000;
          chunkTimeout = 300000;
        };
        models = builtins.mapAttrs (_: m: {
          inherit (m) name;
          tool_call = true;
          interleaved.field = "reasoning_content";
          modalities = {
            input = [ "text" ] ++ lib.optional (m.image or false) "image";
            output = [ "text" ];
          };
          limit = {
            inherit (m) context;
            output = 32768;
          };
        }) localModels;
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
