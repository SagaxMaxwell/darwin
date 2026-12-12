{ pkgs, ... }:

{
  home.file."Library/Application Support/tabularis/config.json".source =
    (pkgs.formats.json { }).generate "tabularis-config.json"
      {
        followSystemTheme = true;
      };
}
