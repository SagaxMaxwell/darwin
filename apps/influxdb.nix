{ pkgs, ... }:

{
  home = {
    packages = [ pkgs.influxdb2 ];
    sessionVariables.INFLUXD_HTTP_BIND_ADDRESS = "127.0.0.1:8086";
  };
}
