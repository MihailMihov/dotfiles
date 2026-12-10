{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
let
  lily = "${config.home.homeDirectory}/lily-qwen4/target/release/lily";
  llamaServer = lib.getExe' inputs.llama-cpp.packages.${pkgs.stdenv.hostPlatform.system}.default "llama-server";
  models = "${config.home.homeDirectory}/models";
  gguf = "${models}/Qwen4-35B-A3B-GGUF";

  localModels = {
    "Qwen4-35B-A3B" = {
      name = "Qwen4 35B-A3B q8 (lily)";
      cmd = "${lily} --model ${models}/Qwen4-35B-A3B-lily-q8 --bind 127.0.0.1:\${PORT} --max-seq 262144 --ngram-lock --mtp-drafts 1";
      context = 262144;
      image = true;
    };
    "Qwen4-35B-A3B-q4-xl" = {
      name = "Qwen4 35B-A3B q4-xl (lily)";
      cmd = "${lily} --model ${models}/Qwen4-35B-A3B-lily-q4-xl --bind 127.0.0.1:\${PORT} --max-seq 262144 --mtp-drafts 1";
      context = 262144;
      image = true;
    };
    "Qwen4-35B-A3B-gguf-q8_0" = {
      name = "Qwen4 35B-A3B Q8_0 (llama.cpp)";
      cmd = "${llamaServer} -m ${gguf}/Qwen4-35B-A3B-Q8_0.gguf --spec-type draft-mtp -md ${gguf}/mtp-Qwen4-35B-A3B-Q8_0.gguf --spec-draft-n-max 1 -ub 2048 -c 262144 --jinja --port \${PORT}";
      context = 262144;
    };
    "Qwen4-35B-A3B-gguf-bf16" = {
      name = "Qwen4 35B-A3B BF16 (llama.cpp)";
      cmd = "${llamaServer} -m ${gguf}/Qwen4-35B-A3B-BF16.gguf --spec-type draft-mtp -md ${gguf}/mtp-Qwen4-35B-A3B-BF16.gguf --spec-draft-n-max 1 -ub 2048 -c 131072 --jinja --port \${PORT}";
      context = 131072;
    };
    "Qwen3.8-Flash-Next" = {
      name = "Qwen3.8 Flash Next q4-xl (lily)";
      cmd = "${lily} --model ${models}/Qwen3.8-Flash-Next-lily-q4-xl --bind 127.0.0.1:\${PORT} --max-seq 262144";
      context = 262144;
      image = true;
    };
  };

  llamaSwapConfig = (pkgs.formats.yaml { }).generate "llama-swap.yaml" {
    models = builtins.mapAttrs (_: m: {
      inherit (m) cmd;
    }) localModels;
  };
in
{
  imports = [
    inputs.nix-wrapper-modules.homeModules.neovim
    inputs.moodle-sync.homeModules.default
  ];

  home.stateVersion = "26.11";

  home.file.iCloud.source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/Library/Mobile Documents/com~apple~CloudDocs";

  xdg.configFile.nvim.source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/repos/config/nvim";

  home.packages = with pkgs; [
    google-cloud-sdk
    gws
    lima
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

  programs.antigravity-cli = {
    enable = true;
  };

  programs.opencode = {
    enable = true;
    settings = {
      model = "lily/Qwen4-35B-A3B";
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
