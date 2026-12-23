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
    mcp.servers.kitesurf = {
      command = lib.getExe pkgs.chrome-devtools-mcp;
      args = [
        "--wsEndpoint=wss://kitesurf.dev/devtools/browser"
        "--no-usage-statistics"
        "--no-performance-crux"
      ];
      env.CHROME_DEVTOOLS_MCP_NO_UPDATE_CHECKS = "1";
    };

    claude-code = {
      enable = true;
      enableMcpIntegration = true;
    };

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
