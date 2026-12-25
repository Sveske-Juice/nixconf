{self, ...}: {
  flake.nixosModules.ct-traccar = let
    name = "traccar";
    domain = "traccar.lan.waltherbox.org";
    ip = "192.168.1.88";
    webPort = 8082;
    trackerPort = 5027;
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

      bindMounts."/var/lib/private/traccar" = {
        hostPath = hostDataDir;
        isReadOnly = false;
      };

      config = {
        imports = [
          self.nixosModules.base
        ];

        # The bind mount above makes nspawn create /var/lib/private as 0755.
        # systemd wants 0700 there to keep DynamicUser state private, so fix it.
        systemd.tmpfiles.rules = ["z /var/lib/private 0700 root root -"];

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
