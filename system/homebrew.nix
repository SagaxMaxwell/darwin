{ config, ... }:

{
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
      cleanup = "zap";
    };

    taps = [
      "acsandmann/tap"
      "netbirdio/tap"
    ];

    brews = [
      # Manage the service in apps/rift.nix.
      "acsandmann/tap/rift"
    ];

    casks = [
      "anytype"
      "blender"
      # "epic-games"
      "ghostty"
      "iloader"
      "netbirdio/tap/netbird-ui"
      "shottr"
      "sfm"
      "steam"
      "tabularis"
      "zed"
      "zed-delta"
    ];
  };

  # Include Homebrew in the system PATH.
  environment.systemPath = [
    "${config.homebrew.prefix}/bin"
    "${config.homebrew.prefix}/sbin"
  ];
}
