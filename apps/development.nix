{ pkgs, ... }:

{
  home.packages = [
    pkgs.curl
    pkgs.tix
    pkgs.nixfmt
    pkgs.gh
    pkgs.oxfmt
    pkgs.ruff
    pkgs.ty
    pkgs.uv
    pkgs.rustup
    pkgs.omnidiff
  ];

  programs.bun.enable = true;
}
