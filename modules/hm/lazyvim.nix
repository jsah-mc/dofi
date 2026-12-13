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

    plugins.colorscheme = ''
      return {
        {
          "LazyVim/LazyVim",
          opts = {
            colorscheme = "noctalia",
          },
        },
      }
    '';
  };
}
