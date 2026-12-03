{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    systems.url = "github:nix-systems/default/main";
    determinate.url = "github:DeterminateSystems/determinate/main";
    darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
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
                "gh"
                "git"
                "hf"
                "lua-language-server"
                "neovim"
                "opencode"
                "openconnect"
                "qemu"
                "tea"
                "tree-sitter-cli"
                "uv"
              ];
              casks = [
                {
                  name = "streetpea/streetpea/chiaki-ng";
                  trusted = true;
                }
                "chatgpt"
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
            home-manager.backupFileExtension = "bak";
            home-manager.users.mihail = import ./home.nix;
          }
        ];
      };
    };
}
