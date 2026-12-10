{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    determinate.url = "github:DeterminateSystems/determinate/main";
    neovim-nightly-overlay = {
      url = "github:nix-community/neovim-nightly-overlay/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-wrapper-modules = {
      url = "github:nix-community/nix-wrapper-modules";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    moodle-sync = {
      url = "github:MihailMihov/moodle-sync/main";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    llama-cpp = {
      url = "github:ggml-org/llama.cpp";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{
      nixpkgs,
      determinate,
      darwin,
      home-manager,
      nix-wrapper-modules,
      ...
    }:
    let
      neovimModule = nixpkgs.lib.modules.importApply ./neovim.nix inputs;
    in
    {
      formatter = nixpkgs.lib.genAttrs [ "aarch64-darwin" ] (
        system: nixpkgs.legacyPackages.${system}.nixfmt-tree
      );

      packages.aarch64-darwin.neovim = (nix-wrapper-modules.lib.evalModule neovimModule).config.wrap {
        pkgs = nixpkgs.legacyPackages.aarch64-darwin;
      };
      darwinConfigurations.mihail-mbp = darwin.lib.darwinSystem {
        modules = [
          determinate.darwinModules.default

          home-manager.darwinModules.default

          {
            system.stateVersion = 7;

            determinateNix.customSettings.use-xdg-base-directories = true;

            nixpkgs = {
              hostPlatform = "aarch64-darwin";
              config.allowUnfree = true;
            };

            security.pam.services.sudo_local = {
              touchIdAuth = true;
              reattach = true;
            };

            users.users.mihail.home = "/Users/mihail";

            homebrew = {
              enable = true;
              enableZshIntegration = true;
              user = "mihail";
              casks = [
                {
                  name = "streetpea/streetpea/chiaki-ng";
                  trusted = true;
                }
                "crossover"
                "firefox"
                "ghostty"
                "prismlauncher"
                "spotify"
                "stremio"
                "utm"
              ];
              taps = [ "streetpea/streetpea" ];
              onActivation.cleanup = "zap";
            };

            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.extraSpecialArgs = { inherit inputs; };
            home-manager.users.mihail = {
              imports = [
                ./home.nix
                (nix-wrapper-modules.lib.getInstallModule {
                  name = "neovim";
                  value = neovimModule;
                })
              ];
            };
          }
        ];
      };
    };
}
