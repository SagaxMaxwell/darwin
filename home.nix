{
  imports = [
    ./editor/fresh.nix
    ./editor/mitos.nix
    ./editor/zed.nix
    ./apps/terminal.nix
    ./apps/backup.nix
    ./apps/development.nix
    ./apps/containers.nix
    ./apps/influxdb.nix
    ./apps/git.nix
    ./apps/agents.nix
    ./apps/pi.nix
    ./apps/herdr.nix
    ./apps/mpv.nix
    ./apps/zen.nix
    ./apps/tabularis.nix
    ./apps/rift.nix
    ./apps/autostart.nix
  ];

  home.stateVersion = "26.11";
  xdg.enable = true;
}
