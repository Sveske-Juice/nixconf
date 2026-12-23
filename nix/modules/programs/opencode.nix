{
  flake.nixosModules.opencode = {pkgs, ...}: {
    environment.systemPackages = with pkgs; [
      opencode
    ];
  };
}
