inputs:
{
  pkgs,
  lib,
  wlib,
  ...
}:
{
  imports = [ wlib.wrapperModules.neovim ];

  package = inputs.neovim-nightly-overlay.packages.${pkgs.stdenv.hostPlatform.system}.default;
  settings.config_directory = lib.mkDefault ./nvim;
  specs.treesitter = [ (pkgs.vimPlugins.nvim-treesitter.withPlugins (p: [ p.haskell ])) ];
  runtimePkgs = [ pkgs.lua-language-server ];
}
