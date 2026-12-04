{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    systems.url = "github:nix-systems/default/main";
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
      url = "git+file:///Users/mihail/repos/moodle-sync";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{
      nixpkgs,
      systems,
      determinate,
      darwin,
      home-manager,
      ...
    }:
    {
      formatter = nixpkgs.lib.genAttrs (import systems) (
        system: nixpkgs.legacyPackages.${system}.nixfmt-tree
      );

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

            users.users.mihail.home = "/Users/mihail";

            homebrew = {
              enable = true;
              user = "mihail";
              brews = [
                "colima"
                "docker"
                "docker-buildx"
                "openconnect"
              ];
              casks = [
                {
                  name = "streetpea/streetpea/chiaki-ng";
                  trusted = true;
                }
                "codex"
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
            home-manager.users.mihail = import ./home.nix;
          }
        ];
      };
    };
}
