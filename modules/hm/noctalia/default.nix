{ ... }:
{
  xdg.configFile."noctalia/templates/nvim.lua".text = ''
    local colors = {
      bg = "{{colors.surface.default.hex}}",
      surface = "{{colors.surface_container.default.hex}}",
      fg = "{{colors.on_surface.default.hex}}",
      muted = "{{colors.on_surface_variant.default.hex}}",
      primary = "{{colors.primary.default.hex}}",
      secondary = "{{colors.secondary.default.hex}}",
      tertiary = "{{colors.tertiary.default.hex}}",
      error = "{{colors.error.default.hex}}",
      outline = "{{colors.outline_variant.default.hex}}",
    }

    vim.cmd("highlight clear")
    vim.o.background = "dark"
    vim.o.termguicolors = true
    vim.g.colors_name = "noctalia"

    local highlights = {
      Normal = { fg = colors.fg, bg = colors.bg },
      NormalFloat = { fg = colors.fg, bg = colors.surface },
      Comment = { fg = colors.muted, italic = true },
      Constant = { fg = colors.tertiary },
      String = { fg = colors.secondary },
      Identifier = { fg = colors.fg },
      Function = { fg = colors.primary },
      Statement = { fg = colors.primary },
      Type = { fg = colors.secondary },
      Special = { fg = colors.tertiary },
      Error = { fg = colors.error },
      CursorLine = { bg = colors.surface },
      Visual = { bg = colors.outline },
      Search = { fg = colors.bg, bg = colors.secondary },
      IncSearch = { fg = colors.bg, bg = colors.primary },
      StatusLine = { fg = colors.fg, bg = colors.surface },
      Pmenu = { fg = colors.fg, bg = colors.surface },
      DiagnosticError = { fg = colors.error },
      DiagnosticWarn = { fg = colors.tertiary },
      DiagnosticInfo = { fg = colors.secondary },
      DiagnosticHint = { fg = colors.primary },
    }

    for group, style in pairs(highlights) do
      vim.api.nvim_set_hl(0, group, style)
    end
  '';
  xdg.configFile."noctalia/dofi.toml".source = ./noctalia-config.toml;
  programs.noctalia = {
    enable = true;
    settings = {
      wallpaper.directory = "/home/joseph/Pictures/Wallpapers";
      theme.templates = {
        enable_builtin_templates = true;
        builtin_ids = [
          "gtk3"
          "gtk4"
          "kcolorscheme"
          "qt"
        ];
        user.nvim = {
          input_path = "$XDG_CONFIG_HOME/noctalia/templates/nvim.lua";
          output_path = "$XDG_CONFIG_HOME/nvim/colors/noctalia.lua";
        };
      };
    };
  };
}
