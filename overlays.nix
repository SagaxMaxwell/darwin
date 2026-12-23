{ inputs, system }:

final: _: {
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

  opengrep = final.stdenvNoCC.mkDerivation (finalAttrs: {
    pname = "opengrep";
    version = "2.1.0";
    src = final.fetchurl {
      url = "https://github.com/opengrep/opengrep/releases/download/v${finalAttrs.version}/opengrep_osx_arm64";
      hash = "sha256-C+tgEhw/FwLAruNMCnygJZmQLxZnb1TkqV8xeDjxm90=";
    };
    dontUnpack = true;
    dontStrip = true;
    installPhase = ''install -Dm755 "$src" "$out/bin/opengrep"'';
    meta.mainProgram = "opengrep";
  });

  inherit (inputs.cleansys.packages.${system}) cleansys;
  inherit (inputs.material-osc.packages.${system}) material-osc;
  inherit (inputs.omnidiff.packages.${system}) omnidiff;
}
