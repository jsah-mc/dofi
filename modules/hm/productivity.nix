{ pkgs, ... }:

{
  programs.chromium.enable = true;

  home.packages = [
    (pkgs._1password-gui.override {
      polkitPolicyOwners = [ "joseph" ];
    })
  ];

  home.sessionVariables.BROWSER = "chromium";

  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "text/html" = "chromium-browser.desktop";
      "application/xhtml+xml" = "chromium-browser.desktop";
      "x-scheme-handler/http" = "chromium-browser.desktop";
      "x-scheme-handler/https" = "chromium-browser.desktop";
    };
  };
}
