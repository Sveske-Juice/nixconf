{self, ...}: {
  flake.nixosModules.user-dr3y = {
    lib,
    config,
    isVM,
    pkgs,
    ...
  }: {
    preferences = {
      user = {
        name = "dr3y";
        email = "sveske_juice@tuta.com";
        gpgKey = "44B31C98B111DF02";
        terminal = "kitty";
        browser = "librewolf";
        filemanager = "luciole";
      };

      pamU2f = {
        enable = !isVM;
        mappings."${config.preferences.user.name}" = [
          config.keys.securityKeys.primary.pamU2f
          config.keys.securityKeys.backup.pamU2f
        ];
      };
    };

    deploy-gpg.enable = config.preferences.secrets;

    imports =
      [
        self.nixosModules.pam-u2f
        self.nixosModules.syncthing
        self.nixosModules.cisco-ssh

        self.nixosModules.noctalia
        self.nixosModules.kitty
        self.nixosModules.librewolf
        self.nixosModules.luciole
        self.nixosModules.keepassxc
      ]
      ++ lib.optionals isVM [
        self.nixosModules.neovim
      ]
      ++ lib.optionals (!isVM) [
        # No need for these big packages to be included in VMs
        # too speed up build process
        self.nixosModules.ocr
        self.nixosModules.libreoffice
        self.nixosModules.neovim-max

        self.nixosModules.gaming
        self.nixosModules.virt-manager
        self.nixosModules.docker

        self.nixosModules.spotify
        self.nixosModules.vesktop
        self.nixosModules.obsidian
        self.nixosModules.mullvad
        self.nixosModules.remmina
        self.nixosModules.signal
        # wait for electron update
        # self.nixosModules.bitwarden-desktop
        self.nixosModules.orca-slicer
        self.nixosModules.cura-slicer
        self.nixosModules.blender
        self.nixosModules.godot-mono
        self.nixosModules.filezilla
        self.nixosModules.localsend
        self.nixosModules.netbird
        self.nixosModules.opencode
      ];

    environment.systemPackages = with pkgs; [
      minicom
    ];
  };
}
