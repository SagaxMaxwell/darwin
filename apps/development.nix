{ pkgs, ... }:

{
  home.packages = [
    pkgs.tix
    pkgs.nixfmt
    pkgs.nix-init
    pkgs.oxfmt
    pkgs.ruff
    pkgs.ty
    pkgs.uv
    pkgs.rustup
    pkgs.omnidiff
    pkgs.rgx
    pkgs.tribuchet
  ];

  programs = {
    bun.enable = true;
    devenv = {
      enable = true;
      enableNushellIntegration = true;
    };
  };
}
