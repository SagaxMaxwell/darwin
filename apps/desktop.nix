{
  config,
  lib,
  pkgs,
  ...
}:

let
  opacityToHex =
    opacity:
    lib.fixedWidthString 2 "0" (lib.toLower (lib.toHexString (builtins.floor (opacity * 255 + 0.5))));
  zen = config.programs.zen-browser;
in
{
  imports = [ ./rift.nix ];

  home.activation.tabularisAppearance = lib.hm.dag.entryAfter [ "linkGeneration" ] (
    lib.hm.generators.mkImpureConfigMerger {
      inherit pkgs;
      format = "json";
      empty = "{}";
      jqOperation = "$dynamic * $static";
      path = "${config.home.homeDirectory}/Library/Application Support/tabularis/config.json";
      staticSettings = (pkgs.formats.json { }).generate "tabularis-appearance.json" {
        followSystemTheme = true;
      };
    }
  );

  # Keep the browser's existing profile registry.
  home.file."${zen.configPath}/profiles.ini".enable = false;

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

      profiles.default = {
        path = "hcmqs6l8.Default (release)-1-1796307042517";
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
        background-color = "#${opacityToHex 0.8}000000";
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
        quantumult-x = [
          "-a"
          "/Applications/Quantumult X.app"
        ];
        shottr = [
          "-g"
          "-a"
          "/Applications/Shottr.app"
        ];
        zen = [
          "-a"
          "${config.home.homeDirectory}/Applications/Home Manager Apps/${zen.finalPackage.applicationName}.app"
        ];
      };
}
