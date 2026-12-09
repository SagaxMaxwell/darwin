{
  config,
  lib,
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

  xdg.configFile = {
    "mpv/fonts/material-osc_google_sans_flex.ttf".source =
      pkgs.material-osc + "/fonts/material-osc_google_sans_flex.ttf";
    "mpv/fonts/material-osc_icons.otf".source = pkgs.material-osc + "/fonts/material-osc_icons.otf";
    "mpv/scripts/material-osc.lua".source = pkgs.material-osc + "/scripts/material-osc.lua";
    "mpv/scripts/jumpskip.lua".source = pkgs.mpv-jumpskip-src + "/jumpskip.lua";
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
        settings = {
          "browser.startup.page" = 3;
          "zen.theme.content-element-separation" = 0;
        };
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
      extraMakeWrapperArgs = [
        "--prefix"
        "PATH"
        ":"
        (lib.makeBinPath [
          pkgs.curl
          pkgs.lapse
          pkgs.fswatch
        ])
      ];
      profiles.artcnn.glsl-shader = pkgs.artcnn-src + "/GLSL/ArtCNN_C4F16.glsl";
      scriptOpts = {
        "material-osc" = {
          sponsorblock_should_use = "yes";
          sponsorblock_auto_skip_categories = "sponsor";
          sponsorblock_show_submit = "no";
          sponsorblock_show_voting = "no";
        };
        "material-osc-updater".mode = "never";
        jumpskip = {
          auto_skip = "yes";
          autoskip_types = "intro,recap,outro";
          enable_submission = "no";
        };
      };
      scripts = [
        pkgs.mpvScripts.skipsilence
        pkgs.mpvScripts.thumbfast
      ];
    };
  };

  home.packages = [
    pkgs.curl
    pkgs.lapse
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
          "${config.home.homeDirectory}/Applications/Home Manager Apps/${zen.finalPackage.applicationName}.app"
        ];
        RunAtLoad = true;
        LimitLoadToSessionType = "Aqua";
      };
    };
  };
}
