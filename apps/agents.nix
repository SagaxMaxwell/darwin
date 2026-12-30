{
  config,
  lib,
  pkgs,
  ...
}:

let
  inherit (config.home) homeDirectory;
in
{
  imports = [ ./agent-mcp.nix ];

  home.sessionVariables = {
    GC_SESSION = "herdr";
    GC_SUPERVISOR_ENV = "GC_SESSION";
  };

  home.packages = [
    pkgs.gascity
    pkgs.kitesurf
    pkgs.chrome-devtools-mcp
  ];

  programs = {
    antigravity-cli = {
      enable = true;
      enableMcpIntegration = true;
      mutableSettings = true;
      settings.editor = lib.getExe pkgs.mitos;
    };

    codex = {
      enable = true;
      mutableSettings = true;
      enableMcpIntegration = true;
      settings.projects = {
        "${homeDirectory}/Documents/airport".trust_level = "trusted";
        "${homeDirectory}/Documents/darwin".trust_level = "trusted";
        "${homeDirectory}/Documents/nixos".trust_level = "trusted";
      };
    };
  };
}
