{ config, lib, pkgs, inputs, ... }:

let
  system = pkgs.stdenv.hostPlatform.system;

  # inputs.quickshell is an overlay that adds `quickshell` to nixpkgs.
  # Apply it to our own pkgs so qs links the same Qt 6.12 as the QML
  # modules below (the flake's prebuilt package pins an older nixpkgs
  # with Qt 6.10 and its plugins are rejected as incompatible).
  pkgsSeam = pkgs.appendOverlays [ inputs.quickshell.overlays.default ];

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
    paths = [ pkgsSeam.quickshell ];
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

  seamConfigToml = ./shell/config.toml;

  # seam-cli's flake builds aws-lc-sys with AWS_LC_SYS_USE_SYSTEM=1 (set by
  # nixpkgs' cargo setup hook) but nothing provides a system AWS-LC, so the
  # build panics. Build the bundled AWS-LC from source instead.
  # Its cleanSourceWith filter also drops src/templates/wallpaper.txt
  # (.txt isn't an allowed suffix) which include_str!! needs, so fetch the
  # full source at the same rev as the flake.lock pin.
  seamCliSrc = pkgs.fetchFromGitHub {
    owner = "jsah-mc";
    repo = "seam-cli";
    rev = "3dd1f166136e51a7dc04ef9c0970adfc37f41c4e";
    hash = "sha256-LAa5Wa0g8I98ocDM9JK7hzoOYxlX4epZaCwWq9rY0ac=";
  };

  seamCli = (inputs.seam-cli.packages.${system}.default).overrideAttrs (old: {
    src = seamCliSrc;
    nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [
      pkgs.cmake
      pkgs.go
      pkgs.perl
    ];
    preBuild = (old.preBuild or "") + "\nunset AWS_LC_SYS_USE_SYSTEM\n";
  });
in
{
  home.packages = [ quickshell seamCli ] ++ qmlPackages ++ (with pkgs; [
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

  # The shell lives in this repo at modules/hm/shell/<name>.
  home.file.".config/quickshell/seam".source = ./shell/seam;

  # config.toml renders this into qt5ct/qt6ct palettes on every `seam generate`.
  xdg.configFile."seam/templates/qtct-colors.conf".source = ./shell/qtct-colors.conf;

  # KDE apps read their palette from kdeglobals; follow Seam's generated scheme.
  xdg.configFile."kdeglobals".source =
    config.lib.file.mkOutOfStoreSymlink "${config.xdg.dataHome}/color-schemes/Seam.colors";

  # ~/.config/seam is mutable state: config.toml is rewritten live and
  # seam-cli writes generated/ files, so seed it with a copy instead.
  home.activation.installSeamConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    seam_dir="''${XDG_CONFIG_HOME:-$HOME/.config}/seam"
    if [ ! -e "$seam_dir/config.toml" ]; then
      mkdir -p "$seam_dir/generated"
      install -m 644 ${seamConfigToml} "$seam_dir/config.toml"
    fi
  '';
}
