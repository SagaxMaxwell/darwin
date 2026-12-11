{
  imports = [
    ./editor/fresh.nix
    ./editor/zed.nix
    ./apps/terminal.nix
    ./apps/development.nix
    ./apps/desktop.nix
    ./apps/rift.nix
    ./apps/autostart.nix
  ];

  home.stateVersion = "26.11";
  xdg.enable = true;
}
