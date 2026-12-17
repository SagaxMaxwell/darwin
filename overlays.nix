{ inputs, system }:

final: _: {
  inherit (inputs.llm-agents.packages.${system})
    gascity
    kitesurf
    agent-browser
    pi
    ;
  inherit (inputs.mcp-servers-nix.packages.${system}) chrome-devtools-mcp;
  tribuchet = inputs.tribuchet.packages.${system}.default;
  inherit (inputs.multiverse.packages.${system}) mvs;
  inherit (inputs) artcnn-src mpv-jumpskip-src;

  lapse =
    let
      src = final.fetchurl {
        url = "https://github.com/Schwponaco-org/lapse/releases/download/v2.6.0/lapse-macos-arm64";
        hash = "sha256-93bM2XOtF4Jpk4tNuyo/qGBuaB8dK0C3/HlqfiLhw9Y=";
      };
    in
    final.runCommand "lapse-2.6.0" { meta.mainProgram = "lapse"; } ''
      install -Dm755 ${src} "$out/bin/lapse"
    '';

  inherit (inputs.cleansys.packages.${system}) cleansys;
  inherit (inputs.material-osc.packages.${system}) material-osc;
  inherit (inputs.omnidiff.packages.${system}) omnidiff;
}
