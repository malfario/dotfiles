{ ... }:

{
  # Identificación y red
  networking.hostName = "nixos";
  networking.networkmanager.enable = true;

  # IP estática en la interfaz cableada local (NetworkManager no la gestiona)
  networking.networkmanager.unmanaged = [ "eno1" ];
  networking.interfaces.eno1 = {
    useDHCP = false;
    ipv4.addresses = [{
      address = "172.26.0.2";
      prefixLength = 16;
    }];
  };
  networking.defaultGateway = {
    address = "172.26.0.1";
    interface = "eno1";
  };
  networking.nameservers = [ "172.26.0.1" "1.1.1.1" ];

  services.openssh = {
    enable = true;
    openFirewall = true;
    settings = {
      PermitRootLogin = "no";
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      AllowUsers = [ "rleblic@172.26.0.0/24" ];
    };
  };
}
