{ pkgs, ... }:

{
  home.packages = [
    pkgs.podman
    pkgs.buildkit
  ];

  # New machines only. Never resize or replace a user's existing VM.
  xdg.configFile."containers/containers.conf.d/20-machine.conf".source =
    (pkgs.formats.toml { }).generate "podman-machine.conf"
      {
        machine = {
          cpus = 6;
          memory = 4096;
          disk_size = 100;
        };
      };

  programs.nushell.extraConfig = ''
    def --env podman-dev [] {
      let vm = "podman-machine-default"
      let machines = (podman machine list --format json | from json)
      if ($machines | is-empty) {
        podman machine init --now
      } else if ($machines | any {|m| $m.Name == $vm }) {
        if not ($machines | any {|m| $m.Name == $vm and $m.Running }) {
          podman machine start $vm
        }
      } else {
        error make {msg: "Select your existing Podman machine manually"}
      }
      let socket = (podman machine inspect $vm --format '{{.ConnectionInfo.PodmanSocket.Path}}' | str trim)
      $env.DOCKER_HOST = $"unix://($socket)"
      podman info
    }
  '';
}
