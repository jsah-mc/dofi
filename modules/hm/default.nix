{ pkgs, ... }:

{
  home.username = "joseph";
  home.homeDirectory = "/home/joseph"; # Use "/Users/jdoe" on macOS
  home.stateVersion = "26.05";
  programs.home-manager.enable = true;
  services.polkit-gnome.enable = true;

  home.packages = with pkgs; [
    ripgrep
    fd
    zsh-completions
    grim
    satty
    slurp
    wl-clipboard
  ];

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    completionInit = "autoload -U compinit && compinit -C";
    autocd = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    history = {
      size = 10000;
      save = 10000;
      append = true;
      ignoreDups = true;
      share = true;
    };

    shellAliases = {
      ls = "eza --icons auto";
      ll = "eza -lh --icons auto";
      la = "eza -lah --icons auto";
      lt = "eza --tree --icons auto";
      cat = "bat --paging=never";
      g = "git";
      lg = "lazygit";
    };

    initContent = ''
      bindkey '^[[A' history-beginning-search-backward
      bindkey '^[[B' history-beginning-search-forward
    '';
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
    ./noctalia
    ./lazyvim.nix
    ./ai.nix
    ./productivity.nix
    ./zed.nix
    ./theming.nix
  ];
}

