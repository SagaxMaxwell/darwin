{
  lib,
  pkgs,
  ...
}:

let
  weeklyMaintenance = {
    Weekday = 7;
    Hour = 1;
    Minute = 15;
  };
in
{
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
      substituters = lib.mkAfter [ "https://nix-community.cachix.org" ];
      trusted-public-keys = lib.mkAfter [
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      ];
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

  nixpkgs.config.allowUnfree = true;
}
