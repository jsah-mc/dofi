{ pkgs, ... }:

{
  home.username = "joseph";
  home.homeDirectory = "/home/joseph"; # Use "/Users/jdoe" on macOS
  home.stateVersion = "26.05";
  programs.home-manager.enable = true;

  home.packages = with pkgs; [
    ripgrep
    fd
  ];
  imports = [
    ./development.nix
    ./hyprland
    ./kitty.nix
    ./noctalia.nix
    ./lazyvim.nix
  ];
}

