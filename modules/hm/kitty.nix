{ pkgs, ... }:

{
  home.packages = [
    pkgs.nerd-fonts.jetbrains-mono
  ];

  programs.kitty = {
    enable = true;
    font = {
      name = "JetBrainsMono Nerd Font";
      size = 10;
    };
    settings = {
      enable_audio_bell = "no";
      confirm_os_window_close = 0;
      cursor_shape = "beam";
    };
    extraConfig = ''
      include ./themes/noctalia.conf

      window_padding_width 5
    '';
  };
}
