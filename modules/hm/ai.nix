{ pkgs, ... }:

{
  home.packages = with pkgs; [
    codex
    github-copilot-cli
    claude-code
    opencode
    antigravity-cli
    aider-chat
    goose-cli
    qwen-code
    devin-cli
    amp-cli
    chatgpt
  ];

  programs.hermes-agent = {
    enable = true;
    desktop.enable = true;
  };
  services.hermes-agent = {
    enable = true;
    gateway.enable = true;
    settings.display.skin = "noctalia";
  };
}
