{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
let
  localModels = {
    "Muse-Glimmer-1.5-30B-INT4" = {
      name = "Muse Glimmer 1.5 30B (Splash)";
      context = 1048576;
      input = [
        "text"
        "image"
        "video"
      ];
      efforts = [
        "low"
        "medium"
        "high"
        "xhigh"
      ];
    };
    "NemoChonk-Nano-95B-oQ4e-mtp" = {
      name = "Mistral 5 Nano 95B-A7B (oMLX)";
      context = 1048576;
      input = [
        "text"
        "image"
      ];
      efforts = [
        "low"
        "high"
        "max"
      ];
    };
  };
in
{
  imports = [
    inputs.moodle-sync.homeModules.default
    inputs.sops-nix.homeModules.default
  ];

  home.stateVersion = "26.11";

  home.file.iCloud.source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/Library/Mobile Documents/com~apple~CloudDocs";

  home.packages = with pkgs; [
    google-cloud-sdk
    gws
    lima
    tree
    openconnect
    uv
  ];

  home.sessionVariables.EDITOR = "nvim";

  sops = {
    defaultSopsFile = ./secrets.yaml;
    age.sshKeyPaths = [ "${config.home.homeDirectory}/.ssh/id_ed25519" ];
    secrets.omlx_api_key = { };
  };

  launchd.agents.omlx = {
    enable = true;
    config = {
      ProgramArguments = [
        "${config.home.homeDirectory}/repos/omlx/venv/bin/omlx"
        "serve"
        "--model-dir"
        "${config.home.homeDirectory}/models"
      ];
      RunAtLoad = true;
      KeepAlive = true;
      StandardOutPath = "${config.home.homeDirectory}/Library/Logs/omlx.log";
      StandardErrorPath = "${config.home.homeDirectory}/Library/Logs/omlx.log";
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
      provider.omlx = {
        npm = "@ai-sdk/openai-compatible";
        name = "Local models";
        options = {
          baseURL = "http://127.0.0.1:8000/v1";
          apiKey = "{file:${config.sops.secrets.omlx_api_key.path}}";
          setCacheKey = true;
        };
        models = builtins.mapAttrs (_: m: {
          inherit (m) name;
          tool_call = true;
          reasoning = true;
          interleaved.field = "reasoning_content";
          variants = lib.genAttrs m.efforts (e: {
            reasoningEffort = e;
          });
          modalities = {
            inherit (m) input;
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
