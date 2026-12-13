{ pkgs, ... }:

{
  home.packages = with pkgs; [
    uv
    rustup
    git
    gh
    jq
    just
    gnumake
    cmake
    pkg-config
    shellcheck
  ];

  programs.vscode.enable = true;

  programs.mise = {
    enable = true;
    globalConfig.tools = {
      python = "latest";
      go = "latest";
      node = "latest";
      pnpm = "latest";
    };
  };
}
