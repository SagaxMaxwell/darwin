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
  zen = config.programs.zen-browser.finalPackage;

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

  programs = {
    zen-browser = {
      enable = true;
      darwin.packageMode = "signed";
      unwrappedPackage = pkgs.zen-browser-unwrapped;

      policies = {
        DisableAppUpdate = true;
        SearchEngines.Default = "Google";
        DontCheckDefaultBrowser = true;

        ExtensionSettings."adguardadblocker@adguard.com" = {
          installation_mode = "force_installed";
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/adguard-adblocker/latest.xpi";
        };

        # Apply this to existing profiles without managing profiles.ini.
        Preferences."zen.theme.content-element-separation" = {
          Value = 0;
          Status = "default";
        };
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
      (k: v: {
        enable = true;
        domain = "gui";
        config = {
          ProgramArguments = [ "/usr/bin/open" ] ++ v;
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
        tailscale = [
          "-g"
          "-a"
          "/Applications/Tailscale.app"
        ];
        zen = [
          "-a"
          "${config.home.homeDirectory}/Applications/Home Manager Apps/${zen.applicationName}.app"
        ];
      };
}
