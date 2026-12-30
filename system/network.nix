{
  networking = {
    computerName = "Maxwell's macOS";
    hostName = "maxwells-macos";
  };

  programs.oxssh = {
    enable = true;
    replaceOpenSsh = true;
  };

  services = {
    openssh.enable = false;
    oxsshd = {
      enable = true;
      ports = [ 22 ];
      hostKeys = [ "/etc/ssh/ssh_host_ed25519_key" ];
    };
  };
}
