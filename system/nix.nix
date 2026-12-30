let
  weeklyMaintenance = weekday: {
    Weekday = weekday;
    Hour = 1;
    Minute = 15;
  };
in
{
  determinateNix = {
    determinateNixd.garbageCollector.strategy = "disabled";

    customSettings = {
      extra-experimental-features = [ "pipe-operators" ];
      use-xdg-base-directories = true;
      min-free = 8589934592;
      max-free = 21474836480;
      http3 = true;
      http2 = true;
      http-connections = 50;
      max-substitution-jobs = 32;
      extra-substituters = [ "https://nix-community.cachix.org" ];
      extra-trusted-public-keys = [
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      ];
      require-sigs = true;
    };
  };

  launchd.daemons = {
    nix-gc.serviceConfig = {
      ProgramArguments = [
        "/nix/var/nix/profiles/default/bin/nix-collect-garbage"
        "--delete-older-than"
        "30d"
      ];
      StartCalendarInterval = [ (weeklyMaintenance 3) ];
    };

    nix-optimise.serviceConfig = {
      ProgramArguments = [
        "/nix/var/nix/profiles/default/bin/nix"
        "store"
        "optimise"
      ];
      StartCalendarInterval = [ (weeklyMaintenance 7) ];
    };
  };

  nixpkgs.config.allowUnfree = true;
}
