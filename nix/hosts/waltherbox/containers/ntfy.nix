{self, ...}: {
  flake.nixosModules.ct-ntfy = let
    name = "ntfy";
    domain = "ntfy.waltherbox.org";
    ip = "192.168.1.89";
    webPort = 2586;
    hostDataDir = "/fast/apps/ntfy";
  in {
    containers.proxy.config.services.caddy.virtualHosts."${domain}".extraConfig = ''
      import cf_tls_waltherbox
      reverse_proxy http://${ip}:${toString webPort} {
        flush_interval -1
      }
    '';

    containers."${name}" = {
      autoStart = true;
      privateNetwork = true;
      hostBridge = "br-lan";
      localAddress = "${ip}/24";
      extraFlags = ["--resolv-conf=off"];

      bindMounts."/var/lib/private/ntfy-sh" = {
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

          firewall.allowedTCPPorts = [webPort];
        };

        services.ntfy-sh = {
          enable = true;
          settings = {
            base-url = "https://${domain}";
            listen-http = "0.0.0.0:${toString webPort}";
            behind-proxy = true;
            keepalive-interval = "45s";
            auth-default-access = "deny-all";
            web-root = "disable";
          };
        };

        preferences.host.name = "${name}";
        system.stateVersion = "26.05";
      };
    };
  };
}
