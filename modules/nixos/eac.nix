{ ... }:

{
  boot.kernelPackages = pkgs.linuxPackages_cachyos-eac-bin;
  chaotic.cachyos-eac.enable = true;
  specialisation.eac.configuration = { pkgs, ... }: {
    nixpkgs.config.allowUnfreePackages = [ "epic-games-launcher" ];
    environment.systemPackages = [ pkgs.epic-games-launcher ];
  };
}