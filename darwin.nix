{
  lib,
  pkgs,
  ...
}:

let
  inherit (import ./flake.nix) nixConfig;
  hostName = "MacBook";
  userName = "maxwellsagax";
  easytierConfig = "/etc/easytier/private.toml";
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
    settings.experimental-features = [
      "nix-command"
      "flakes"
      "pipe-operator"
    ];
    settings.use-xdg-base-directories = true;
    settings.http3 = true;
    settings.http2 = true;
    settings.http-connections = 50;
    settings.max-substitution-jobs = 32;
    settings.substituters = lib.mkAfter nixConfig.extra-substituters;
    settings.trusted-public-keys = lib.mkAfter nixConfig.extra-trusted-public-keys;

    gc = {
      automatic = true;
      interval = [
        {
          Weekday = 7;
          Hour = 1;
          Minute = 15;
        }
      ];
      options = "--delete-older-than 30d";
    };

    optimise = {
      automatic = true;
      interval = [
        {
          Weekday = 7;
          Hour = 1;
          Minute = 15;
        }
      ];
    };
  };

  # Allow unfree packages.
  nixpkgs.config.allowUnfree = true;

  # Network.
  networking = {
    computerName = hostName;
  };
  services.openssh.enable = true;

  environment.systemPackages = [ pkgs.easytier ];
  launchd.daemons.easytier.serviceConfig = {
    ProgramArguments = [
      (lib.getExe' pkgs.easytier "easytier-core")
      "--config-file"
      easytierConfig
      "--rpc-portal"
      "127.0.0.1:15888"
    ];
    KeepAlive.PathState.${easytierConfig} = true;
  };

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
      dock.orientation = "right";
      dock.autohide = true;
      dock.autohide-delay = 0.5;
      dock.tilesize = 48;
      dock.mru-spaces = false;
      dock.show-recents = false;
      dock.showMissionControlGestureEnabled = true;
      dock.showAppExposeGestureEnabled = true;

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
