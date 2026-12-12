{
  config,
  ...
}:

let
  zen = config.programs.zen-browser;
  copiedApps = config.targets.darwin.copyApps.directory;
in
{
  # Login items. macOS reaches the Aqua session before any user service, so
  # launchd with LimitLoadToSessionType = "Aqua" is the native anchor here.
  launchd.agents = {
    adguard-mini = {
      enable = true;
      domain = "gui";
      config = {
        ProgramArguments = [
          "/usr/bin/open"
          "-g"
          "-a"
          "/Applications/AdGuard Mini.app"
        ];
        RunAtLoad = true;
        LimitLoadToSessionType = "Aqua";
      };
    };

    ghostty = {
      enable = true;
      domain = "gui";
      config = {
        ProgramArguments = [
          "/usr/bin/open"
          "-a"
          "/Applications/Ghostty.app"
        ];
        RunAtLoad = true;
        LimitLoadToSessionType = "Aqua";
      };
    };

    sfm = {
      enable = true;
      domain = "gui";
      config = {
        ProgramArguments = [
          "/usr/bin/open"
          "-a"
          "/Applications/SFM.app"
        ];
        RunAtLoad = true;
        LimitLoadToSessionType = "Aqua";
      };
    };

    shottr = {
      enable = true;
      domain = "gui";
      config = {
        ProgramArguments = [
          "/usr/bin/open"
          "-g"
          "-a"
          "/Applications/Shottr.app"
        ];
        RunAtLoad = true;
        LimitLoadToSessionType = "Aqua";
      };
    };

    zen = {
      enable = true;
      domain = "gui";
      config = {
        ProgramArguments = [
          "/usr/bin/open"
          "-a"
          "${config.home.homeDirectory}/${copiedApps}/${zen.finalPackage.applicationName}.app"
        ];
        RunAtLoad = true;
        LimitLoadToSessionType = "Aqua";
      };
    };
  };
}
