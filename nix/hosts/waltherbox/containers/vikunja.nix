{self, ...}: {
  flake.nixosModules.ct-vikunja = let
    name = "vikunja";
    ip = "192.168.1.87";
    webPort = 3456;
    domain = "tasks.lan.waltherbox.org";
    dataDir = "/fast/apps/${name}";
    secretsFile = "/run/secrets/vikunja.env";
  in
    {config, ...}: {
      containers.proxy.config.services.caddy.virtualHosts."${domain}".extraConfig = ''
        import cf_tls_waltherbox
        import lan_only
        reverse_proxy http://${ip}:${toString webPort}
      '';

      sops.secrets."vikunja/service_secret" = {};
      sops.templates."vikunja.env" = {
        content = ''
          VIKUNJA_SERVICE_SECRET=${config.sops.placeholder."vikunja/service_secret"}
        '';
        # FIXME: this should be done on all containers where we use sops templates?
        restartUnits = ["container@${name}.service"];
      };

      containers."${name}" = {
        autoStart = true;
        privateNetwork = true;
        hostBridge = "br-lan";
        localAddress = "${ip}/24";
        extraFlags = ["--resolv-conf=off"];

        bindMounts = {
          "${secretsFile}" = {
            hostPath = config.sops.templates."vikunja.env".path;
            isReadOnly = true;
          };
          "/var/lib/postgresql" = {
            hostPath = "${dataDir}/postgres";
            isReadOnly = false;
          };
          "/var/lib/private/vikunja" = {
            hostPath = "${dataDir}/files";
            isReadOnly = false;
          };
        };

        config = {
          imports = [
            self.nixosModules.base
          ];
          networking = {
            useHostResolvConf = false;
            nameservers = ["192.168.1.71"];
            defaultGateway = "192.168.1.1";
            firewall.allowedTCPPorts = [webPort];
          };

          services.postgresql = {
            enable = true;
            ensureDatabases = [name];
            ensureUsers = [
              {
                inherit name;
                ensureDBOwnership = true;
              }
            ];
          };

          # The bind mount above makes nspawn create /var/lib/private as 0755.
          # systemd wants 0700 there to keep DynamicUser state private, so fix it.
          systemd.tmpfiles.rules = ["z /var/lib/private 0700 root root -"];

          services.vikunja = {
            enable = true;
            port = webPort;
            frontendScheme = "https";
            frontendHostname = domain;
            environmentFiles = [secretsFile];

            database = {
              type = "postgres";
              host = "/run/postgresql";
              user = name;
              database = name;
            };

            settings = {
              service = {
                enableregistration = true;
              };
              auth = {
                local.enabled = true;
                # TODO: SSO
              };
            };
          };

          preferences.host.name = "${name}";
          system.stateVersion = "26.05";
        };
      };
    };
}
