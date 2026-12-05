{
  config,
  pkgs,
  ...
}:

let
  zen = config.programs.zen-browser;
in
{
  imports = [ ./rift.nix ];

  home.file = {
    "${zen.configPath}/profiles.ini".force = true;
    "Library/Application Support/tabularis/config.json".source =
      (pkgs.formats.json { }).generate "tabularis-config.json"
        {
          followSystemTheme = true;
        };
  };

  programs = {
    zen-browser = {
      enable = true;
      darwin.packageMode = "signed";

      policies = {
        SearchEngines.Default = "Google";
        DontCheckDefaultBrowser = true;

        ExtensionSettings."adguardadblocker@adguard.com" = {
          installation_mode = "force_installed";
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/adguard-adblocker/latest.xpi";
        };
      };

      profiles.zen-nix = {
        id = 0;
        isDefault = true;
        path = "zen-nix";
        settings."zen.theme.content-element-separation" = 0;
        spaceRouting.defaultExternalRoute = "most-recent-space";
      };
    };

    mpv = {
      enable = true;
      config = {
        hwdec = "auto";
        vo = "gpu-next";
        gpu-api = "auto";
        osc = false;
        # 80% opacity in mpv's #AARRGGBB format.
        background-color = "#cc000000";
      };
      scripts = [
        pkgs.mpvScripts.autosubsync-mpv
        pkgs.mpvScripts.skipsilence
        pkgs.mpvScripts.smartskip
        pkgs.mpvScripts.sponsorblock-minimal
        pkgs.mpvScripts.uosc
        pkgs.mpvScripts.thumbfast
      ];
    };
  };

  home.packages = [
    pkgs.anime4k
    pkgs.syncplay
  ];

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

    quantumult-x = {
      enable = true;
      domain = "gui";
      config = {
        ProgramArguments = [
          "/usr/bin/open"
          "-a"
          "/Applications/Quantumult X.app"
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
          "${config.home.homeDirectory}/Applications/Home Manager Apps/${zen.finalPackage.applicationName}.app"
        ];
        RunAtLoad = true;
        LimitLoadToSessionType = "Aqua";
      };
    };
  };
}
