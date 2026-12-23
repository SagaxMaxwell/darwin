{
  config,
  lib,
  pkgs,
  ...
}:

let
  fontFallbacks = [
    "Monaspace Neon Var"
    "Cascadia Code NF"
    "Maple Mono NF"
    "Maple Mono NF CN"
    "Recursive"
    "Sarasa Mono SC"
    "Sarasa Term SC"
  ];
in
{

  # Expose the bundled Ghostty CLI.
  home.sessionPath = [ "/Applications/Ghostty.app/Contents/MacOS" ];

  home.packages = [
    pkgs.nix-output-monitor
    pkgs.nix-tree
    pkgs.broot
    pkgs.ast-grep
    pkgs.fd
    pkgs.mcat
    pkgs.cleansys
    pkgs.resterm
    pkgs.ripgrep
    pkgs.sendme
    pkgs.zstd
    pkgs.mvs
    pkgs.zmx
    pkgs.oxssh
    pkgs.dnsglobe
    pkgs.bitwarden-cli
    pkgs.chrony
    pkgs.nvtop
  ];

  programs = {

    # Shells.
    bash.enable = true;

    fish.enable = true;

    nushell = {
      enable = true;
      loadSessionVariables = true;
      settings.edit_mode = "helix";
    };

    zsh = {
      enable = true;
      autosuggestion.enable = true;
      syntaxHighlighting.enable = true;
    };

    # Shell environment.
    starship.enable = true;

    # Command-line tools.
    tealdeer.enable = true;

    atuin.enable = true;

    bottom = {
      enable = true;
      settings.styles = {
        widgets = {
          text = "reset";
          widget_title = "reset";
          border_color = "reset";
        };
        graphs = {
          graph_color = "reset";
          legend_text = "reset";
        };
      };
    };

    yazi.enable = true;

    zoxide.enable = true;

    ghostty = {
      enable = true;

      # Install the app through Homebrew.
      package = null;

      settings = {
        command = lib.getExe config.programs.nushell.package;
        env = "XDG_CONFIG_HOME=${config.xdg.configHome}";
        font-family = fontFallbacks;
        theme = "light:GitHub Dark Dimmed,dark:IR Black";
        background-opacity = 0.8;
        background-opacity-cells = true;
        background-blur = true;
      };
    };
  };
}
