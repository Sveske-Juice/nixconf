{inputs, ...}: let
  inherit (inputs.nixpkgs) lib;
in {
  flake.lib.mkLateralusDisko = {
    rootDisk,
    rootDiskSize ? null,
    bootSize ? "1G",
    swapSize ? "1G",
    enrollFido2 ? false,
  }: {
    disko.devices = {
      disk = {
        main = {
          type = "disk";
          device = rootDisk;
          imageSize = lib.mkIf (rootDiskSize != null) rootDiskSize;
          content = {
            type = "gpt";
            partitions = {
              ESP = {
                size = bootSize;
                type = "EF00";
                content = {
                  type = "filesystem";
                  format = "vfat";
                  mountpoint = "/boot";
                  mountOptions = ["defaults" "umask=0077"];
                };
              };

              swap = {
                size = swapSize;
                content = {
                  type = "swap";
                  randomEncryption = true;
                  discardPolicy = "both";
                };
              };

              root = {
                size = "100%";
                content = {
                  type = "luks";
                  name = "cryptroot";

                  inherit enrollFido2;
                  enrollRecovery = enrollFido2;
                  extraFido2EnrollArgs = lib.optionals enrollFido2 [
                    "--fido2-with-user-presence=true"
                    "--fido2-with-user-verification=true"
                  ];

                  settings = {
                    allowDiscards = true;
                  };
                  content = {
                    type = "filesystem";
                    format = "ext4";
                    mountpoint = "/";
                    mountOptions = ["defaults" "noatime"];
                  };
                };
              };
            };
          };
        };
      };
    };
  };
}
