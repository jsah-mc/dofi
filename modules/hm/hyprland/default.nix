{ ... }:

{
  xdg.configFile = {
    "hypr/hyprland.lua".source = ./hyprland.lua;
    "hypr/monitors.lua".source = ./monitors.lua;
    "hypr/autostart.lua".source = ./autostart.lua;
    "hypr/appearance.lua".source = ./appearance.lua;
    "hypr/input.lua".source = ./input.lua;
    "hypr/programs.lua".source = ./programs.lua;
    "hypr/keybindings.lua".source = ./keybindings.lua;
    "hypr/window-rules.lua".source = ./window-rules.lua;
    "hypr/theme.lua".source = ./theme.lua;
  };
}
