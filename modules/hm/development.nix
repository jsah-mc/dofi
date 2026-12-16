{ config, lib, pkgs, ... }:

let
  vscodeSettings = {
    "breadcrumbs.enabled" = false;
    "editor.minimap.enabled" = false;
    "window.commandCenter" = false;
    "window.titleBarStyle" = "native";
    "window.customTitleBarVisibility" = "never";
    "window.menuStyle" = "custom";
    "workbench.colorTheme" = "NoctaliaTheme";
    "window.menuBarVisibility" = "compact";
    "workbench.activityBar.location" = "hidden";
    "workbench.editor.showTabs" = false;
    "workbench.layoutControl.enabled" = false;
    "workbench.statusBar.visible" = false;
  };
  vscodeSettingsFile = pkgs.writeText "vscode-settings.json" (builtins.toJSON vscodeSettings);
in
{
  home.packages = with pkgs; [
    uv
    rustup
    python3
    git
    gh
    jq
    just
    gnumake
    cmake
    pkg-config
    shellcheck
    eza
    fzf
    bat
    zoxide
    btop
    lazygit
    delta
    direnv
    nixd
    nixfmt
    watchexec
    hyperfine
    yq-go
    nil
  ];

  programs.vscode.enable = true;

  home.activation.mergeVSCodeSettings = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    if [ -n "$DRY_RUN_CMD" ]; then
      echo "Would merge Nix settings into ${config.xdg.configHome}/Code/User/settings.json"
    else
      settings_file="${config.xdg.configHome}/Code/User/settings.json"
      mkdir -p "$(dirname "$settings_file")"
      settings_tmp="$(mktemp "$settings_file.XXXXXX")"
      trap 'rm -f "$settings_tmp"' EXIT

      if [ -e "$settings_file" ]; then
        ${pkgs.jq}/bin/jq -s '.[0] * .[1]' \
          "$settings_file" ${vscodeSettingsFile} > "$settings_tmp"
      else
        ${pkgs.jq}/bin/jq '.' ${vscodeSettingsFile} > "$settings_tmp"
      fi

      chmod 0644 "$settings_tmp"
      mv "$settings_tmp" "$settings_file"
      trap - EXIT
    fi
  '';

  programs.mise = {
    enable = true;
    globalConfig = {
      settings.all_compile = false;
      tools = {
        python = "latest";
        go = "latest";
        node = "latest";
        pnpm = "latest";
      };
    };
  };
}
