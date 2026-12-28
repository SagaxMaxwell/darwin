{ inputs, system }:

_: _: {
  inherit (inputs.nixpkgs-darwin-compat.legacyPackages.${system})
    devenv
    herdr
    herdr-core
    herdr-desktop
    mcp-nixos
    podman
    ;

  inherit (inputs.llm-agents.packages.${system})
    gascity
    kitesurf
    agent-browser
    pi
    ;
  inherit (inputs.mcp-servers-nix.packages.${system}) chrome-devtools-mcp;
  inherit (inputs.mitos.packages.${system}) mitos;
  inherit (inputs.oxssh.packages.${system}) oxssh;
  inherit (inputs.dnsglobe.packages.${system}) dnsglobe;
  inherit (inputs.multiverse.packages.${system}) mvs;
  inherit (inputs) artcnn-src mpv-jumpskip-src;
  tribuchet = inputs.tribuchet.packages.${system}.default;

  inherit (inputs.cleansys.packages.${system}) cleansys;
  inherit (inputs.material-osc.packages.${system}) material-osc;
  inherit (inputs.omnidiff.packages.${system}) omnidiff;
}
