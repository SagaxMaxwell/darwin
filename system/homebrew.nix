{ config, pkgs, ... }:

{
  brew-nix.enable = true;

  home-manager.users.${config.system.primaryUser}.home.packages = [
    pkgs.brewCasks.anytype
    pkgs.brewCasks.blender
    pkgs.brewCasks.flectar-mail
    pkgs.brewCasks.fluxdown
    pkgs.brewCasks.iloader
    pkgs.brewCasks.tabularis
    pkgs.brewCasks.zed-delta
  ];

  # Pin Homebrew with Nix.
  nix-homebrew = {
    enable = true;
    user = config.system.primaryUser;

    # Disable Homebrew analytics.
    extraEnv.HOMEBREW_NO_ANALYTICS = "1";
  };

  homebrew = {
    enable = true;
    global.brewfile = true;

    onActivation = {
      autoUpdate = true;
      upgrade = true;
      cleanup = "uninstall";

      # Activation drops XDG_CONFIG_HOME; read the user's trust file.
      extraEnv.XDG_CONFIG_HOME = config.home-manager.users.${config.system.primaryUser}.xdg.configHome;
    };

    taps = [
      "acsandmann/tap"
      "netbirdio/tap"
      "hyperb1iss/tap"
      "t21dev/tap"
    ];

    brews = [
      # Manage the service in apps/rift.nix.
      "acsandmann/tap/rift"
      # Required by the netbird-ui cask.
      "netbirdio/tap/netbird"
      "lsr"
    ];

    casks = [
      "epic-games"
      "hyperb1iss/tap/hypercolor-app"
      "netbirdio/tap/netbird-ui"
      "sfm"
      "steam"
      "t21dev/tap/kitab"
    ];
  };

  # Include Homebrew in the system PATH.
  environment.systemPath = [
    "${config.homebrew.prefix}/bin"
    "${config.homebrew.prefix}/sbin"
  ];
}
