{ config, lib, pkgs, inputs, ... }:

let
  system = pkgs.stdenv.hostPlatform.system;

  qmlPackages = with pkgs.qt6Packages; [
    qt5compat
    qtdeclarative
    qtimageformats
    qtmultimedia
    qtpositioning
    qtquicktimeline
    qtsensors
    qtsvg
    qtvirtualkeyboard
    qtwayland
  ] ++ (with pkgs.kdePackages; [
    kirigami
    kirigami-addons
    qqc2-desktop-style
    syntax-highlighting
  ]);

  quickshell = pkgs.symlinkJoin {
    name = "quickshell-seam";
    paths = [ inputs.quickshell.packages.${system}.default ];
    nativeBuildInputs = [ pkgs.makeWrapper ];

    postBuild = ''
      for bin in "$out/bin/qs" "$out/bin/quickshell"; do
        if [ -e "$bin" ]; then
          wrapProgram "$bin" \
            --prefix NIXPKGS_QT6_QML_IMPORT_PATH : ${lib.makeSearchPath "lib/qt-6/qml" qmlPackages} \
            --prefix QT_PLUGIN_PATH : ${lib.makeSearchPath "lib/qt-6/plugins" qmlPackages} \
            --prefix XDG_DATA_DIRS : ${lib.makeSearchPath "share" qmlPackages}
        fi
      done
    '';
  };

  seamConfigToml = "${inputs.seam}/dots/.config/seam/config.toml";
in
{
  home.packages = [ quickshell inputs.seam-cli.packages.${system}.default ] ++ qmlPackages ++ (with pkgs; [
    bluez
    brightnessctl
    cava
    cliphist
    ddcutil
    file
    hyprpicker
    hyprsunset
    imagemagick
    jetbrains-mono
    kdePackages.kdialog
    libnotify
    material-symbols
    networkmanager
    playerctl
    pavucontrol
    readexpro
    swappy
    xdg-utils
    yq-go
  ]);

  # The Quickshell config is read-only at runtime, so a store symlink works.
  home.file.".config/quickshell/seam".source = "${inputs.seam}/dots/.config/quickshell/seam";

  # ~/.config/seam is mutable state: config.toml is rewritten live and
  # seam-cli writes generated/ files, so seed it with a copy instead.
  home.activation.installSeamConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    seam_dir="''${XDG_CONFIG_HOME:-$HOME/.config}/seam"
    if [ ! -e "$seam_dir/config.toml" ]; then
      mkdir -p "$seam_dir/generated"
      cp ${seamConfigToml} "$seam_dir/config.toml"
    fi
  '';
}
