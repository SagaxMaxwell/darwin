{
  description = "macOS configuration";

  inputs = {
    determinate.url = "https://flakehub.com/f/DeterminateSystems/determinate/*";
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nixpkgs-darwin-compat.url = "github:NixOS/nixpkgs/1e69be93f90631933f1b6cb823bc985c152d2575";
    nix-homebrew.url = "github:zhaofengli/nix-homebrew";
    brew-nix = {
      url = "github:BatteredBunny/brew-nix";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.nix-darwin.follows = "nix-darwin";
      inputs.brew-api.follows = "brew-api";
    };
    brew-api = {
      url = "github:BatteredBunny/brew-api";
      flake = false;
    };
    uv2nix = {
      url = "github:pyproject-nix/uv2nix";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.pyproject-nix.follows = "pyproject-nix";
    };
    pyproject-nix = {
      url = "github:pyproject-nix/pyproject.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    cleansys = {
      url = "git+https://github.com/sorinirimies/cleansys";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    material-osc = {
      url = "git+https://github.com/brahmkshatriya/material-osc";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    tribuchet.url = "git+https://github.com/Mic92/tribuchet";
    multiverse.url = "github:fzakaria/nixpkgs-multiverse/f562fcb376b5197ccaf1f7fe4687694ac1fec086";
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    llm-agents.url = "github:numtide/llm-agents.nix";
    mitos.url = "github:mitos-editor/mitos";
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    vykar = {
      url = "github:borgbase/vykar/v0.31.0";
      inputs.rust-overlay.follows = "rust-overlay";
    };
    shuck.url = "github:ewhauser/shuck";
    oxssh = {
      url = "github:sirati/oxssh";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dnsglobe = {
      url = "github:514-labs/dnsglobe";
      inputs.nixpkgs.follows = "nixpkgs";
    };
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
    kusold-skills = {
      url = "github:kusold/agent-skills/8dbbcc35bdb5e890679648d3162733095ca32277";
      flake = false;
    };
    agent-browser-skills = {
      url = "github:vercel-labs/agent-browser/d0f06133e8e30f699c6ac7d435e4dd04c899beea";
      flake = false;
    };
    compound-engineering-skills = {
      url = "github:EveryInc/compound-engineering-plugin/3530b8678fbd9fe70cec9e216f8f0625111a8f98";
      flake = false;
    };
    iuliandita-skills = {
      url = "github:iuliandita/skills/1c2e6bb364a364fa2390aa9595a3677af197454c";
      flake = false;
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

      templates = {
        python-uv = inputs.uv2nix.templates.hello-world;
        python-pyproject = inputs.pyproject-nix.templates.pyproject;
      };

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
          inputs.oxssh.darwinModules.default
          ./system/homebrew.nix
          nix-homebrew.darwinModules.nix-homebrew
          inputs.brew-nix.darwinModules.default
          home-manager.darwinModules.home-manager
          {
            nixpkgs.hostPlatform = system;
            system.configurationRevision = inputs.self.rev or inputs.self.dirtyRev or null;

            nixpkgs.overlays = [
              inputs.rust-overlay.overlays.default
              (import ./overlays.nix { inherit inputs system; })
            ];

            home-manager.users.maxwellsagax.imports = [
              ./home.nix
              (import ./apps/agent-skills.nix { inherit inputs; })
              inputs.zen-browser.homeModules.beta
            ];
          }
        ];
      };
    };
}
