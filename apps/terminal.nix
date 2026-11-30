{ inputs, pkgs, ... }:

let
  inherit (pkgs.stdenv.hostPlatform) system;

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

  home.packages = with pkgs; [
    nix-output-monitor
    nix-tree
    broot
    ast-grep
    fd
    mcat
    mole-cleaner
    resterm
    ripgrep
    sendme
    zstd
    wireguard-tools
    inputs.multiverse.packages.${system}.mvs
  ];

  programs = {

    # Shells.
    bash.enable = true;

    fish.enable = true;

    nushell = {
      enable = true;
      loadSessionVariables = true;
    };

    zsh = {
      enable = true;
      autosuggestion.enable = true;
      syntaxHighlighting.enable = true;
    };

    # Shell environment.
    devenv = {
      enable = true;
      enableNushellIntegration = true;
    };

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
        font-family = fontFallbacks;
        theme = "light:GitHub Dark Dimmed,dark:IR Black";
        background-opacity = 0.8;
        background-opacity-cells = true;
        background-blur = true;
      };
    };
  };
}
