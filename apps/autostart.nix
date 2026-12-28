{
  config,
  lib,
  pkgs,
  ...
}:

let
  zen = config.programs.zen-browser;
  copiedApps = "${config.home.homeDirectory}/${config.targets.darwin.copyApps.directory}";
in
{
  home.packages = [ pkgs.shottr ];

  # Start login items in the Aqua session.
  launchd.agents =
    lib.mapAttrs
      (_: args: {
        enable = true;
        domain = "gui";
        config = {
          ProgramArguments = [ "/usr/bin/open" ] ++ args;
          RunAtLoad = true;
          LimitLoadToSessionType = "Aqua";
        };
      })
      {
        adguard-mini = [
          "-g"
          "-a"
          "/Applications/AdGuard Mini.app"
        ];
        ghostty = [
          "-a"
          "${copiedApps}/Ghostty.app"
        ];
        sfm = [
          "-a"
          "/Applications/SFM.app"
        ];
        shottr = [
          "-g"
          "-a"
          "${copiedApps}/Shottr.app"
        ];
        zen = [
          "-a"
          "${copiedApps}/${zen.finalPackage.applicationName}.app"
        ];
      };
}
