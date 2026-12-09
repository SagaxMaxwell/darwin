{
  lib,
  pkgs,
  ...
}:

let
  inherit (import ./flake.nix) nixConfig;
  userName = "maxwellsagax";
  weeklyMaintenance = {
    Weekday = 7;
    Hour = 1;
    Minute = 15;
  };
in
{
  imports = [ ./system/fonts.nix ];

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "hm-backup";
  };

  nix = {
    package = pkgs.lix;
    channel.enable = false;
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
        "pipe-operator"
        "auto-allocate-uids"
        "daemon-trust-override"
      ];
      use-xdg-base-directories = true;
      http3 = true;
      http2 = true;
      http-connections = 50;
      max-substitution-jobs = 32;
      substituters = lib.mkAfter nixConfig.extra-substituters;
      trusted-public-keys = lib.mkAfter nixConfig.extra-trusted-public-keys;
      require-sigs = true;
    };

    gc = {
      automatic = true;
      interval = [ weeklyMaintenance ];
      options = "--delete-older-than 30d";
    };

    optimise = {
      automatic = true;
      interval = [ weeklyMaintenance ];
    };
  };

  # Allow unfree packages.
  nixpkgs.config.allowUnfree = true;

  # Network.
  networking = {
    computerName = "Maxwell's macOS";
    hostName = "maxwells-macos";
  };
  services.openssh.enable = true;

  # Initialize completions through Home Manager.
  programs.zsh.enableGlobalCompInit = false;
  system = {
    stateVersion = 7;
    primaryUser = userName;
    defaults = {
      CustomUserPreferences."com.apple.desktopservices" = {
        DSDontWriteNetworkStores = true;
        DSDontWriteUSBStores = true;
      };
      WindowManager.GloballyEnabled = false;
      dock = {
        orientation = "right";
        autohide = true;
        autohide-delay = 0.5;
        tilesize = 48;
        mru-spaces = false;
        show-recents = false;
        showMissionControlGestureEnabled = true;
        showAppExposeGestureEnabled = true;
      };

      # Use four fingers for Mission Control.
      trackpad.TrackpadThreeFingerVertSwipeGesture = 0;
      trackpad.TrackpadFourFingerVertSwipeGesture = 2;
      finder.FXPreferredViewStyle = "clmv";
      NSGlobalDomain.AppleShowAllExtensions = true;

      # Keep the desktop menu bar visible.
      NSGlobalDomain._HIHideMenuBar = false;

      # Preserve system transparency.
      universalaccess.reduceTransparency = false;

      # Switch appearance automatically.
      NSGlobalDomain.AppleInterfaceStyleSwitchesAutomatically = true;
    };
  };

  users.users.${userName}.home = "/Users/${userName}";
}
