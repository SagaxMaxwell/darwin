{
  description = "macOS configuration";

  inputs = {
    determinate.url = "https://flakehub.com/f/DeterminateSystems/determinate/*";
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-homebrew.url = "github:zhaofengli/nix-homebrew";

    cleansys = {
      url = "git+https://github.com/sorinirimies/cleansys";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    material-osc = {
      url = "git+https://github.com/brahmkshatriya/material-osc";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    tribuchet.url = "git+https://github.com/Mic92/tribuchet";
    multiverse.url = "github:fzakaria/nixpkgs-multiverse";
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
    mpv-jumpskip-src = {
      url = "github:JumpSkip/mpv-jumpskip";
      flake = false;
    };
    artcnn-src = {
      url = "github:Artoriuz/ArtCNN";
      flake = false;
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
      host = "maxwells-macos";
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
          inputs.determinate.darwinModules.default
          inputs.tribuchet.darwinModules.default
          ./system/homebrew.nix
          nix-homebrew.darwinModules.nix-homebrew
          home-manager.darwinModules.home-manager
          {
            nixpkgs.hostPlatform = system;
            system.configurationRevision = inputs.self.rev or inputs.self.dirtyRev or null;

            nixpkgs.overlays = [
              (import ./overlays.nix { inherit inputs system; })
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
