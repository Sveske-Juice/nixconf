{self, ...}: {
  flake.nixosModules.ct-traccar = let
    name = "traccar";
    domain = "traccar.lan.waltherbox.org";
    ip = "192.168.1.88";
    webPort = 8082;
    trackerPort = 5027;
    dataDir = "/var/lib/traccar";
    hostDataDir = "/fast/apps/traccar";
  in {
    containers.proxy.config.services.caddy.virtualHosts."${domain}".extraConfig = ''
      import cf_tls_waltherbox
      import lan_only
      reverse_proxy http://${ip}:${toString webPort}
    '';

    containers."${name}" = {
      autoStart = true;
      privateNetwork = true;
      hostBridge = "br-lan";
      localAddress = "${ip}/24";
      extraFlags = ["--resolv-conf=off"];

      bindMounts."${dataDir}" = {
        hostPath = hostDataDir;
        isReadOnly = false;
      };

      config = {
        imports = [
          self.nixosModules.base
        ];
        networking = {
          useHostResolvConf = false;
          nameservers = ["192.168.1.71"];
          defaultGateway = "192.168.1.1";

          firewall.allowedTCPPorts = [
            webPort
            trackerPort
          ];
        };

        services.traccar = {
          enable = true;
          settings = {
            web.port = toString webPort;
            teltonika.port = toString trackerPort;
          };
        };

        preferences.host.name = "${name}";
        system.stateVersion = "26.05";
      };
    };
  };
}
