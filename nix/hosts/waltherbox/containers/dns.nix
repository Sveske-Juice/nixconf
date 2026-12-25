{self, ...}: {
  flake.nixosModules.ct-dns = let
    name = "dns";
  in {
    containers."${name}" = {
      autoStart = true;
      privateNetwork = true;
      hostBridge = "br-lan";
      localAddress = "192.168.1.71/24";
      extraFlags = ["--resolv-conf=off"];
      config = {
        imports = [
          self.nixosModules.base
        ];
        networking = {
          useHostResolvConf = false;
          nameservers = ["127.0.0.1"];
          defaultGateway = "192.168.1.1";
        };

        services.unbound = {
          enable = true;
          settings.server = {
            interface = ["127.0.0.1"];
            port = 5335;
            access-control = ["127.0.0.0/8 allow"];

            local-zone = [
              ''"waltherbox.org" transparent''
            ];
            local-data = [
              ''"lan.waltherbox.org IN A 192.168.1.69"''

              ''"ntp.lan.waltherbox.org IN A 192.168.1.70"''

              # Local Vhosts
              ''"syncthing.lan.waltherbox.org IN A 192.168.1.72"''
              ''"torrent.lan.waltherbox.org IN A 192.168.1.72"''
              ''"jackett.lan.waltherbox.org IN A 192.168.1.72"''
              ''"sonarr.lan.waltherbox.org IN A 192.168.1.72"''
              ''"radarr.lan.waltherbox.org IN A 192.168.1.72"''
              ''"firefly.lan.waltherbox.org IN A 192.168.1.72"''
              ''"tasks.lan.waltherbox.org IN A 192.168.1.72"''
              ''"traccar.lan.waltherbox.org IN A 192.168.1.72"''
            ];
            local-data-ptr = [
            ];
          };
        };

        services.blocky = {
          enable = true;
          settings = {
            ports.dns = 53;
            upstreams.groups.default = ["127.0.0.1:5335"];
            blocking.blackLists.ads = [
              "https://raw.githubusercontent.com/StevenBlack/hosts/master/hosts"
            ];
            blocking.clientGroupsBlock.default = ["ads"];

            # Disable the RFC 6761 special-use domain block for local domains
            specialUseDomains = {
              enable = false;
            };
          };
        };

        networking.firewall.allowedTCPPorts = [53];
        networking.firewall.allowedUDPPorts = [53];

        preferences.host.name = "${name}";
        system.stateVersion = "26.05";
      };
    };

    systemd.network.networks."52-vb-${name}" = {
      matchConfig.Name = "vb-${name}";
      networkConfig.Bridge = "br-lan";
      linkConfig.RequiredForOnline = "no";
    };
  };
}
