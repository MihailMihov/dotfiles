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
            nixpkgs.hostPlatform = "aarch64-darwin";

            users.users.mihail.home = "/Users/mihail";
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.users.mihail = {
              home.stateVersion = "26.11";
              programs.direnv = {
                enable = true;
                nix-direnv.enable = true;
              };
            };
          }
        ];
      };
    };
}
