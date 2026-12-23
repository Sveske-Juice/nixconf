{
  flake.nixosModules.pam-u2f = {
    config,
    lib,
    pkgs,
    ...
  }: let
    cfg = config.preferences.pamU2f;

    authfileLines =
      lib.mapAttrsToList
      (user: creds: "${user}:${lib.concatStringsSep ":" creds}")
      cfg.mappings;
  in {
    options.preferences.pamU2f = {
      enable = lib.mkEnableOption "PAM U2F second-factor authentication";

      mappings = lib.mkOption {
        type = lib.types.attrsOf (lib.types.listOf lib.types.str);
        default = {};
        description = "Per-user pam_u2f credential entries (keyHandle,publicKey,coseType,options).";
        example = {
          bob = [
            "<keyHandle>,<publicKey>,<coseType>,<options>"
            "<backupKeyHandle>,<backupPublicKey>,<coseType>,<options>"
          ];
        };
      };
    };

    config = lib.mkIf cfg.enable {
      # Without mappings every login fails closed.
      assertions = [
        {
          assertion = cfg.mappings != {};
          message = "preferences.pamU2f.mappings must not be empty when PAM U2F is enabled";
        }
      ];

      environment.systemPackages = with pkgs; [
        yubikey-manager
      ];

      environment.etc."yubico/u2f_keys" = {
        mode = "0644";
        text = lib.concatStringsSep "\n" authfileLines + "\n";
      };

      security.pam.u2f = {
        enable = true;
        control = "required";
        settings = {
          cue = true;
          authfile = "/etc/yubico/u2f_keys";
          # TODO: global constant
          origin = "pam://nixconf";
          appid = "pam://nixconf";
        };
      };

      security.pam.services.sshd.u2f.enable = lib.mkIf config.services.openssh.enable (lib.mkDefault false);
    };
  };
}
