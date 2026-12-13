{ lib, pkgs, ... }:

{
  home.username = "joseph";
  home.homeDirectory = "/home/joseph"; # Use "/Users/jdoe" on macOS
  home.stateVersion = "26.05";
  programs.home-manager.enable = true;
  services.polkit-gnome.enable = true;

  home.packages = with pkgs; [
    ripgrep
    fd
  ];

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autocd = true;
    autosuggestion.enable = false;
    syntaxHighlighting.enable = false;

    history = {
      size = 10000;
      save = 10000;
      append = true;
      ignoreDups = true;
      share = true;
    };

    shellAliases = {
      ls = "eza --icons";
      ll = "eza -lh --icons";
      la = "eza -lah --icons";
      lt = "eza --tree --icons";
      cat = "bat --paging=never";
      g = "git";
      lg = "lazygit";
    };

    initContent = lib.mkMerge [
      (lib.mkOrder 500 ''
        source ${pkgs.zinit}/share/zinit/zinit.zsh
        zinit light zsh-users/zsh-completions
      '')
      (lib.mkOrder 1100 ''
        zinit light Aloxaf/fzf-tab
        zinit light zsh-users/zsh-autosuggestions
        zinit light zsh-users/zsh-history-substring-search
        zinit light zdharma-continuum/fast-syntax-highlighting

        bindkey '^[[A' history-substring-search-up
        bindkey '^[[B' history-substring-search-down
      '')
    ];
  };

  programs.starship = {
    enable = true;
    settings = {
      add_newline = false;
      format = "$directory$git_branch$git_status$character";
      directory.truncation_length = 3;
      character = {
        success_symbol = "[❯](bold green)";
        error_symbol = "[❯](bold red)";
      };
    };
  };

  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
    defaultCommand = "fd --type f --hidden --follow --exclude .git";
    defaultOptions = [
      "--height 40%"
      "--border"
      "--layout=reverse"
    ];
  };

  programs.zoxide = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  imports = [
    ./development.nix
    ./hyprland
    ./kitty.nix
    ./noctalia.nix
    ./lazyvim.nix
    ./ai.nix
    ./productivity.nix
    ./theming.nix
  ];
}

