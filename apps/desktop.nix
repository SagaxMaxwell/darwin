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
        zen = [
          "-a"
          "/Applications/Zen.app"
        ];
      };
}
