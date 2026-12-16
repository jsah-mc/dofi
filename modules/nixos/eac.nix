{ config, lib, ... }:

{
  chaotic.cachyos-eac.enable = true;

  # epic-games-launcher is unfree. This must be top-level: pkgs is shared
  # between the base system and every specialisation, so setting it inside
  # specialisation.eac.configuration would have no effect.
  nixpkgs.config.allowUnfreePackages = [ "epic-games-launcher" ];

  # chaotic.cachyos-eac already defines specialisation.eac (signed CachyOS
  # EAC kernel, lockdown kernel params, LSMs, EAC service). Module-typed
  # options merge, so this only adds the launcher to that specialisation.
  specialisation.eac.configuration = { pkgs, ... }: {
    environment.systemPackages = lib.mkIf config.chaotic.cachyos-eac.enable [
      pkgs.epic-games-launcher
    ];
  };
}
