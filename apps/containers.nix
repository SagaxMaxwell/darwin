{ pkgs, ... }:

{
  home.packages = [
    pkgs.podman
    pkgs.buildkit
  ];
}
