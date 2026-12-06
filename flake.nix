{
  description = "macOS configuration";

  nixConfig = {
    extra-substituters = [
      "https://nix-community.cachix.org"
    ];
    extra-trusted-public-keys = [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
    ];
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-homebrew.url = "github:zhaofengli/nix-homebrew";
    # Pin the last revision verified to build mvs on Apple Silicon.
    multiverse.url = "github:fzakaria/nixpkgs-multiverse/14c5f364e49d7be945db488624a8a003f724240f";
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    llm-agents.url = "github:numtide/llm-agents.nix";
    mcp-servers-nix = {
      url = "github:natsukium/mcp-servers-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    omnidiff = {
      url = "github:ivankovic/omnidiff";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
  };

  outputs =
    inputs@{
      nix-darwin,
      home-manager,
      nix-homebrew,
      ...
    }:
    let
      inherit (inputs.nixpkgs) lib;
      system = "aarch64-darwin";
      host = "MacBook";
    in
    {
      formatter.${system} = inputs.nixpkgs.legacyPackages.${system}.nixfmt;

      apps.${system}.darwin-rebuild = {
        type = "app";
        program = lib.getExe nix-darwin.packages.${system}.darwin-rebuild;
      };

      checks.${system}.rift-config =
        inputs.self.darwinConfigurations.${host}.config.home-manager.users.maxwellsagax.xdg.configFile."rift/config.toml".source;

      darwinConfigurations.${host} = nix-darwin.lib.darwinSystem {
        modules = [
          ./darwin.nix
          ./system/homebrew.nix
          nix-homebrew.darwinModules.nix-homebrew
          home-manager.darwinModules.home-manager
          {
            nixpkgs.hostPlatform = system;
            system.configurationRevision = inputs.self.rev or inputs.self.dirtyRev or null;

            nixpkgs.overlays = [
              (final: _: {
                inherit (inputs.llm-agents.packages.${system}) gascity kitesurf;
                inherit (inputs.mcp-servers-nix.packages.${system}) chrome-devtools-mcp;
                inherit (inputs.multiverse.packages.${system}) mvs;

                omnidiff = inputs.omnidiff.packages.${system}.default.overrideAttrs (old: {
                  nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ final.pkg-config ];
                  buildInputs = (old.buildInputs or [ ]) ++ [ final.oniguruma ];
                });
              })
            ];

            home-manager.users.maxwellsagax.imports = [
              ./home.nix
              inputs.zen-browser.homeModules.beta
            ];
          }
        ];
      };
    };
}
