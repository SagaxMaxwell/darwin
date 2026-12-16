{
  config,
  lib,
  pkgs,
  ...
}:

let
  hub = config.services.tribuchet-hub;
  host = "${config.networking.localHostName}.local";
in
{
  environment.systemPackages = [ pkgs.tribuchet ];

  services = {
    tribuchet-hub.enable = true;

    tribuchet-worker = {
      enable = true;
      settings = {
        hub = "https://${host}:${toString hub.port}";
        max-jobs = 4;
        sandbox = true;
      };
    };
  };

  # Determinate owns nix.conf on macOS.
  determinateNix.customSettings.trusted-users = [ "root" ] ++ config.nix.settings.trusted-users;

  # Extend the installer-owned group without replacing its existing membership.
  system.activationScripts.users.text = lib.mkAfter ''
    if ! /usr/sbin/dseditgroup -o checkmember -m _tribuchet nixbld >/dev/null; then
      /usr/sbin/dseditgroup -o edit -a _tribuchet -t user nixbld
    fi
  '';
}
