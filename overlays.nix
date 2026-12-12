{ inputs, system }:

final: _: {
  inherit (inputs.llm-agents.packages.${system})
    gascity
    kitesurf
    agent-browser
    pi
    ;
  inherit (inputs.mcp-servers-nix.packages.${system}) chrome-devtools-mcp;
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

  material-osc = final.fetchzip {
    url = "https://github.com/brahmkshatriya/material-osc/releases/download/0.0.15/material-osc.zip";
    hash = "sha256-/9VhLMj3XY7vSH2NPQgi1XNXJvMEN4Uh/IzxjJeYY64=";
    stripRoot = false;
  };

  omnidiff = inputs.omnidiff.packages.${system}.default.overrideAttrs (old: {
    nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ final.pkg-config ];
    buildInputs = (old.buildInputs or [ ]) ++ [ final.oniguruma ];
  });
}
