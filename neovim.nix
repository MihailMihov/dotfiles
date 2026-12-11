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
  specs.treesitter = [ pkgs.vimPlugins.nvim-treesitter.withAllGrammars ];
  runtimePkgs = [
    pkgs.lua-language-server
    pkgs.nixd
    pkgs.nixfmt
  ];
}
