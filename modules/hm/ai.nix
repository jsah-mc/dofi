{ inputs, pkgs, ... }:

{
  imports = [
    inputs.hermes-agent.homeManagerModules.default
  ];

  home.packages = with pkgs; [
    codex
    github-copilot-cli
    claude-code
    opencode
    antigravity-cli
    aider-chat
    goose-cli
    qwen-code
  ];

  programs.hermes-agent.enable = true;
}
