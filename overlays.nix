{ inputs, system }:

_: prev: {
  rustToolchain = prev.rust-bin.selectLatestNightlyWith (
    toolchain:
    toolchain.default.override {
      extensions = [
        "rust-src"
        "rust-analyzer"
        "miri-preview"
        "llvm-tools-preview"
      ];
    }
  );
  inherit (inputs.vykar.packages.${system}) vykar;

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
  inherit (inputs.dnsglobe.packages.${system}) dnsglobe;
  inherit (inputs.multiverse.packages.${system}) mvs;
  inherit (inputs) artcnn-src mpv-jumpskip-src;
  tribuchet = inputs.tribuchet.packages.${system}.default;

  # Darwin file-event checks, see docs/issues.md.
  shuck = inputs.shuck.packages.${system}.shuck.overrideAttrs (old: {
    checkFlags = (old.checkFlags or [ ]) ++ [
      "--skip=watch_survives_an_input_that_vanishes_and_reappears"
      "--skip=check_watch_reruns_when_files_change"
    ];
  });

  inherit (inputs.cleansys.packages.${system}) cleansys;
  inherit (inputs.material-osc.packages.${system}) material-osc;
  inherit (inputs.omnidiff.packages.${system}) omnidiff;
}
