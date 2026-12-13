{ config, lib, ... }:

let
  zen = config.programs.zen-browser;
  copiedApps = config.targets.darwin.copyApps.directory;
in
{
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
          "/Applications/Ghostty.app"
        ];
        sfm = [
          "-a"
          "/Applications/SFM.app"
        ];
        shottr = [
          "-g"
          "-a"
          "/Applications/Shottr.app"
        ];
        zen = [
          "-a"
          "${config.home.homeDirectory}/${copiedApps}/${zen.finalPackage.applicationName}.app"
        ];
      };
}
