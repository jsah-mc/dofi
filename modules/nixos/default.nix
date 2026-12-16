{ config, pkgs, lib, inputs, ... }:

{
  imports = [
    ./configuration.nix
    ./eac.nix
    ./hyprland.nix
    ./nvidia.nix
  ];
}


