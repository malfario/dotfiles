{ ... }:

{
  services.roon-server = {
    enable = true;
    user = "rleblic";
    group = "media";
    openFirewall = true;
  };

  networking.firewall.allowedTCPPorts = [ 55002 ];
}
