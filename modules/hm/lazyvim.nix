{ pkgs, ... }:

{
  programs.lazyvim = {
    enable = true;

    extras = {
      lang.nix.enable = true;
      lang.python.enable = true;
    };

    treesitterParsers = with pkgs.vimPlugins.nvim-treesitter-parsers; [
      nix
      python
    ];

    plugins = {
      colorscheme = ''
        return {
          "keremimo/noctalia.nvim",
          main = "noctalia",
          lazy = false,
          priority = 1000,
          opts = {
            palette_path = vim.fn.expand("~/.config/noctalia/colors.json"),
            transparent = false,
          },
        }
      '';
    };
  };
}
