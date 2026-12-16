{
  imports = [
    ./system/nix.nix
    ./system/tribuchet.nix
    ./system/network.nix
    ./system/defaults.nix
    ./system/zsh.nix
    ./system/fonts.nix
  ];

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "hm-backup";
  };

  users.users.maxwellsagax.home = "/Users/maxwellsagax";
}
