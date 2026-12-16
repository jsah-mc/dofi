{ ... }:

{
  programs.zed-editor = {
    enable = true;

    # Nix-managed settings.json: Zed's own settings UI can't persist changes,
    # edit this file instead.
    mutableUserSettings = false;
    userSettings = {
      agent_servers = {
        devin = {
          type = "registry";
          default_config_options.mode = "bypass";
        };
        amp-acp.type = "registry";
        antigravity-acp.type = "registry";
        github-copilot-cli.type = "registry";
      };
      base_keymap = "VSCode";
      ui_font_size = 16;
      buffer_font_size = 15;
      auto_install_extensions."charmed-icons" = true;
      icon_theme = {
        mode = "system";
        dark = "Warm Charmed Icons";
        light = "Warm Charmed Icons";
      };
      theme = {
        mode = "system";
        light = "Seam Light";
        dark = "Seam Dark";
      };
      status_bar = {
        experimental.show = false;
      };
      title_bar.show = "never";
      tab_bar = {
        show_nav_history_buttons = false;
        show_pinned_tabs_in_separate_row = false;
        show_tab_bar_buttons = false;
      };
      toolbar = {
        breadcrumbs = false;
        quick_actions = false;
        selections_menu = false;
        agent_review = false;
        code_actions = false;
      };
    };
  };
}
