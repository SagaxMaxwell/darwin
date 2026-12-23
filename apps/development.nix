{ pkgs, ... }:

{
  home.packages = [
    pkgs.tix
    pkgs.nixfmt
    pkgs.oxfmt
    pkgs.ruff
    pkgs.ty
    pkgs.uv
    pkgs.rustup
    pkgs.omnidiff
    pkgs.rgx
    pkgs.tribuchet
    pkgs.opengrep
  ];

  programs = {
    bun.enable = true;
    devenv = {
      enable = true;
      enableNushellIntegration = true;
    };
  };
}
