{ config, ... }:

{
  home.file."${config.programs.zen-browser.configPath}/profiles.ini".force = true;

  programs.zen-browser = {
    enable = true;
    darwin.packageMode = "signed";

    policies = {
      SearchEngines.Default = "Google";
      DontCheckDefaultBrowser = true;
      DisableTelemetry = true;
      DisableStudies = true;

      ExtensionSettings = {
        "uBlock0@raymondhill.net".installation_mode = "blocked";
        "adguardadblocker@adguard.com" = {
          installation_mode = "force_installed";
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/adguard-adblocker/latest.xpi";
        };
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
}
