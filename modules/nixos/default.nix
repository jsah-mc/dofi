{ config, pkgs, lib, inputs, ... }:

{
  imports = [
    ./configuration.nix
    ./hyprland.nix
    ./nvidia.nix
  ];
}


