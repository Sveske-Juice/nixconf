{
  flake.nixosModules.base = {
    lib,
    config,
    ...
  }: {
    options = {
      keyGroups = lib.mkOption {
        default = {};
        description = "Attrs of named groups of keys";
        type = lib.types.attrsOf (lib.types.listOf lib.types.str);
      };
      keys = lib.mkOption {
        default = {};
        type = lib.types.submodule {
          options = {
            ssh = lib.mkOption {
              default = {};
              description = "Named public ssh keys";
              type = lib.types.attrsOf lib.types.str;
              example = {
                "host1" = "pubkey1";
                "host2" = "pubkey2";
              };
            };
            syncthing = lib.mkOption {
              default = {};
              description = "Named syncthing IDs";
              type = lib.types.attrsOf (lib.types.submodule {
                options = {
                  id = lib.mkOption {
                    description = "Syncthing device ID";
                    type = lib.types.str;
                  };
                  introducer = lib.mkOption {
                    type = lib.types.bool;
                    default = false;
                  };
                };
              });
            };
            securityKeys = lib.mkOption {
              default = {};
              description = "Named physical security keys and their credentials";
              type = lib.types.attrsOf (lib.types.submodule {
                options = {
                  pamU2f = lib.mkOption {
                    type = lib.types.nullOr lib.types.str;
                    default = null;
                    # TODO: constant
                    description = "pam_u2f credential tuple for pam://nixconf";
                  };
                  ssh = lib.mkOption {
                    type = lib.types.listOf lib.types.str;
                    default = [];
                    description = "FIDO2 SSH public keys on this security key";
                  };
                };
              });
              example = {
                primary = {
                  pamU2f = "<keyHandle>,<publicKey>,<coseType>,<options>";
                };
              };
            };
          };
        };
      };
    };
    config = {
      keyGroups.allSsh = builtins.attrValues config.keys.ssh;

      keys.ssh = {
        "pixel9a" = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKeDUjke9DCqWRgQy7UFiCiTeIid6pXyzSTqYWS7MDf9 u0_a254@localhost";
        "dr3y" = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDwmQPKFQtZ7yluP24DcemFI749jIFLDLly9tsfDDVv8 dr3y";
        "larry" = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDvfZD+HEL1iOARg4RJ0G1pI7N2UBlhM/Kv7Ylc5xl5L larry";
        "walther" = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINqhMvHvKCDTL2d48whxqP+wiWXgQk7KuaM/UTeK0EYd walther@waltherbox";
      };

      keys.securityKeys = {
        primary.pamU2f = "7oVk5sxMHgCZ1ZV+1Y8R6eVTX6yHIFVdMMvW6N+kjPgSeJHSm0LXutnm5H1HCUhTLDHuhskLcnQ8+WogUEVQpw==,kkmohgz/eGQidMKnKkx955RU0bLldC0SEa1E7vzyn5wsJJXiOpTpowqNf9MPWdWDjmipvB0PqBlECg9E6xc69g==,es256,+presence";
        backup.pamU2f = "7mPukDRn89LupPCRbuzvZMtwoy6YpFdMxjZO5KVHDp+AkVsuOMOwOYHI5TwkZWQJ4TSRcHoW969mryUJx/7BOQ==,3yJfwVCfKFSDdJrmSDq4NQ0glECaWCdhPKEJvk5SGg6u2M93PeQ//U7AwmYBlCLFc29zf0EkZs9UGRtBhoHGHA==,es256,+presence";
      };
    };
  };
}
