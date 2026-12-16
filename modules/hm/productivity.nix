{ config, lib, pkgs, ... }:

let
  obsidianVaultTarget = "Documents/Obsidian";
  mkObsidianPlugin =
    {
      id,
      owner,
      version,
      hashes,
    }:
    pkgs.runCommand "obsidian-plugin-${id}" { } ''
      mkdir -p "$out"
      cp ${
        pkgs.fetchurl {
          url = "https://github.com/${owner}/${id}/releases/download/${version}/main.js";
          sha256 = hashes.mainJs;
        }
      } "$out/main.js"
      cp ${
        pkgs.fetchurl {
          url = "https://github.com/${owner}/${id}/releases/download/${version}/manifest.json";
          sha256 = hashes.manifest;
        }
      } "$out/manifest.json"
      cp ${
        pkgs.fetchurl {
          url = "https://github.com/${owner}/${id}/releases/download/${version}/styles.css";
          sha256 = hashes.styles;
        }
      } "$out/styles.css"
    '';
  obsidianCommunityPlugins = [
    {
      pkg = mkObsidianPlugin {
        id = "obsidian-minimal-settings";
        owner = "kepano";
        version = "9.0.0";
        hashes = {
          mainJs = "1i4hzmhh4hsq28xspycrachaqzvxiy25m6g7z2zk7r13cp7f0m7p";
          manifest = "0pwc3q3p5vq88lw1h1x2072d4wf6jynnn59y3yy6w0nayp0zjf10";
          styles = "13322a16zmzlz16yb47n7c51sbn51nb3p78vmksmnyljv9h4f22h";
        };
      };
      settings = {
        lightStyle = "minimal-light";
        darkStyle = "minimal-dark";
        lightScheme = "minimal-default-light";
        darkScheme = "minimal-default-dark";
        lineHeight = 1.5;
        lineWidth = 40;
        lineWidthWide = 50;
        maxWidth = 88;
        textSmall = 13;
        imgGrid = false;
        imgWidth = "img-default-width";
        tableWidth = "table-default-width";
        iframeWidth = "iframe-default-width";
        mapWidth = "map-default-width";
        chartWidth = "chart-default-width";
        colorfulHeadings = false;
        colorfulFrame = false;
        colorfulActiveStates = false;
        trimNames = true;
        labeledNav = true;
        fullWidthMedia = true;
        bordersToggle = false;
        minimalStatus = true;
        focusMode = false;
        underlineInternal = true;
        underlineExternal = true;
        folding = true;
        lineNumbers = false;
        readableLineLength = true;
      };
    }
    {
      pkg = mkObsidianPlugin {
        id = "obsidian-style-settings";
        owner = "community-archive";
        version = "1.0.9";
        hashes = {
          mainJs = "0s3lap1hrrqqbby7qk5dxzw141dkhp2jb9h5nxw5ak5brnmana0q";
          manifest = "1f5zwn3h32xf6r5d9mg38rj5g6qg9dlhn1g04143b89arwhdrzww";
          styles = "1n5zflq3c6i70p82h4vzbdym08rbazqfa2mkrj4klrahpv93fygf";
        };
      };
      settings = {
        "minimal-style@@tabs-style" = "tabs-modern";
        "minimal-style@@hide-help" = true;
        "minimal-style@@hide-settings" = true;
        "minimal-style@@vault-profile-display" = "vault-profile-default";
        "minimal-style@@ribbon-style" = "ribbon-hidden";
        "minimal-style@@window-title-off" = true;
        "minimal-style@@metadata-heading-off" = true;
        "minimal-style@@metadata-add-property-off" = true;
        "minimal-style@@metadata-icons-off" = true;
      };
    }
    {
      pkg = mkObsidianPlugin {
        id = "obsidian-hider";
        owner = "kepano";
        version = "1.7.1";
        hashes = {
          mainJs = "1gjjcdl4c4h6gi1gxm9fmw0dy6qxvz38dkkvakq2l8g5b456pbhs";
          manifest = "0nfkbs0sgxfikcblnn9sxz7qlxqgm3z8m3z1dfwass438djmvbwq";
          styles = "1ibhawpf204wd06rgi7j992r7vl5i6gx3myxzf66rd59gl663spy";
        };
      };
      settings = {
        hideStatus = true;
        hideTabs = true;
        hideScroll = true;
        hideSidebarButtons = true;
        hideTooltips = false;
        hideFileNavButtons = true;
        hideSearchSuggestions = false;
        hideSearchCounts = false;
        hideInstructions = true;
        hidePropertiesReading = true;
        hideVault = true;
      };
    }
  ];
  obsidianProfileId = builtins.substring 0 16 (builtins.hashString "md5" obsidianVaultTarget);
  obsidianProfileSettings = {
    isMaximized = true;
    devTools = false;
    zoom = 0;
    appearance = {
      theme = "theme-dark";
      followsSystem = true;
      colors = {
        "--background-primary" = "#121318";
        "--background-secondary" = "#1e1f25";
        "--titlebar-background" = "hsl(0, 0%, 15%)";
        "--titlebar-background-focused" = "#1e1f25";
        "--status-bar-background" = "#1e1f25";
        "--status-bar-text-color" = "#c5c6d0";
        "--interactive-accent" = "#afc6ff";
      };
    };
    background = "#121318";
  };
  obsidianProfileSettingsFile = pkgs.writeText
    "obsidian-profile-settings.json"
    (builtins.toJSON obsidianProfileSettings);
in
{
  programs.google-chrome = {
    enable = true;
    plasmaSupport = true;
  };

  home.packages = [
    pkgs.nautilus
    (pkgs._1password-gui.override {
      polkitPolicyOwners = [ "joseph" ];
    })
    (pkgs.writeShellApplication {
      name = "dofi-launch-webapp";
      runtimeInputs = [
        pkgs.xdg-utils
        pkgs.libnotify
      ];
      text = ''
        set -euo pipefail

        url=''${1:?usage: dofi-launch-webapp <url> [extra browser args]}

        # --app= windows only work in Chromium-based browsers.
        desktop_id=$(xdg-settings get default-web-browser 2>/dev/null || true)
        case $desktop_id in
          *chrom* | *brave* | *edge* | *opera* | *vivaldi* | *helium*) browsers=("$desktop_id") ;;
          *) browsers=(google-chrome.desktop com.google.Chrome.desktop chromium.desktop) ;;
        esac

        # Read Exec= from the desktop entry, searching the same data dirs
        # the desktop environment does, so a browser it resolved is one this
        # can start.
        IFS=: read -ra data_dirs <<<"''${XDG_DATA_HOME:-$HOME/.local/share}:''${XDG_DATA_DIRS:-/usr/local/share:/usr/share}"
        browser_exec=""
        for browser in "''${browsers[@]}"; do
          for data_dir in "''${data_dirs[@]}"; do
            entry="$data_dir/applications/$browser"
            [[ -f $entry ]] || continue
            while IFS= read -r line || [[ -n $line ]]; do
              line=''${line%$'\r'}
              if [[ $line == Exec=* ]]; then
                browser_exec=''${line#Exec=}
                browser_exec=''${browser_exec%% *}
                break
              fi
            done <"$entry"
            break 2
          done
        done

        if [[ -z $browser_exec ]]; then
          echo "dofi-launch-webapp: web apps need a Chromium-based browser; install google-chrome or chromium" >&2
          notify-send -u critical "Web app needs a browser" "Install a Chromium-based browser to launch web apps." || true
          exit 1
        fi

        exec "$browser_exec" --app="$url" "''${@:2}"
      '';
    })
    (pkgs.writeShellApplication {
      name = "dofi-install-webapp";
      runtimeInputs = [
        pkgs.gum
        pkgs.desktop-file-utils
      ];
      text = ''
        set -euo pipefail

        app_name=''${1:-}
        app_url=''${2:-}
        icon=''${3:-}

        if [[ -z $app_name ]]; then
          app_name=$(gum input --prompt "App name: " --placeholder "e.g. Linear")
        fi
        if [[ -z $app_url ]]; then
          app_url=$(gum input --prompt "URL: " --placeholder "https://...")
        fi
        if [[ -z $icon ]]; then
          icon=$(gum input --prompt "Icon (optional): " --placeholder "e.g. linear" || true)
        fi

        [[ -n $app_name && -n $app_url ]] || {
          echo "usage: dofi-install-webapp [name] [url] [icon]" >&2
          exit 1
        }
        [[ $app_url == http://* || $app_url == https://* ]] || {
          echo "dofi-install-webapp: URL must start with http:// or https://" >&2
          exit 1
        }

        slug=$(printf '%s' "$app_name" | tr '[:upper:]' '[:lower:]' | tr -cs '[:alnum:]' '-' | sed 's/^-*//; s/-*$//')
        [[ -n $slug ]] || slug="webapp"

        desktop_dir="''${XDG_DATA_HOME:-$HOME/.local/share}/applications"
        mkdir -p "$desktop_dir"
        desktop_file="$desktop_dir/$slug.desktop"

        cat > "$desktop_file" <<EOF
        [Desktop Entry]
        Type=Application
        Name=$app_name
        Comment=Web app
        Exec=dofi-launch-webapp "$app_url"
        Icon=''${icon:-web-browser}
        Terminal=false
        Categories=Network;
        StartupWMClass=$slug
        EOF

        update-desktop-database "$desktop_dir" 2>/dev/null || true
        gum style --foreground "#afc6ff" "Installed $desktop_file"
      '';
    })
    (pkgs.writeShellApplication {
      name = "dofi-zoom-web";
      runtimeInputs = [ pkgs.jq ];
      text = ''
        #!/bin/bash
        set -euo pipefail

        url="''${1:-}"
        web_url="https://app.zoom.us/wc/home"

        if [[ $url != *[[:cntrl:]]* && ''${url,,} =~ ^zoom(mtg|us):// ]]; then
          url_no_fragment="''${url%%#*}"
          confno=$(printf '%s\n' "$url_no_fragment" | sed -n 's/.*[?&]confno=\([^&]*\).*/\1/p')

          if [[ $confno =~ ^[A-Za-z0-9_-]+$ ]]; then
            pwd=$(printf '%s\n' "$url_no_fragment" | sed -n 's/.*[?&]pwd=\([^&]*\).*/\1/p')

            if [[ -n $pwd ]]; then
              pwd=$(jq -rn --arg v "$pwd" '[$v | scan("%[0-9A-Fa-f]{2}|[^%]+|%") | if test("^%[0-9A-Fa-f]{2}$") then . else @uri end] | join("")')
              web_url="https://app.zoom.us/wc/join/$confno?pwd=$pwd"
            else
              web_url="https://app.zoom.us/wc/join/$confno"
            fi
          fi
        fi

        exec dofi-launch-webapp "$web_url"
      '';
    })
  ];

  home.sessionVariables.BROWSER = "google-chrome-stable";

  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "text/html" = "com.google.Chrome.desktop";
      "application/xhtml+xml" = "com.google.Chrome.desktop";
      "x-scheme-handler/http" = "com.google.Chrome.desktop";
      "x-scheme-handler/https" = "com.google.Chrome.desktop";
    };
  };

  xdg.desktopEntries.zoom = {
    name = "Zoom";
    comment = "Join Zoom meetings in the browser";
    exec = "dofi-zoom-web %u";
    icon = "zoom";
    mimeType = [
      "x-scheme-handler/zoommtg"
      "x-scheme-handler/zoomus"
    ];
    categories = [ "AudioVideo" ];
    settings.StartupWMClass = "zoom";
  };

  home.file.".local/share/icons/hicolor/scalable/apps/zoom.svg" = {
    source = pkgs.fetchurl {
      url = "https://cdn.simpleicons.org/zoom";
      hash = "sha256-EB25gtPu4xH9+RGC8N6Puz/9bupGyG6GC3HJ1ocVx6U=";
    };
  };

  programs.obsidian = {
    enable = true;
    vaults.notes = {
      target = obsidianVaultTarget;
      settings = {
        communityPlugins = obsidianCommunityPlugins;
      };
    };
    defaultSettings.app = {
      alwaysUpdateLinks = true;
      spellcheck = true;
    };
  };

  home.activation.mergeObsidianProfileSettings = lib.hm.dag.entryAfter [ "obsidian" ] ''
    if [ -n "$DRY_RUN_CMD" ]; then
      echo "Would merge Nix settings into ${config.xdg.configHome}/obsidian/${obsidianProfileId}.json"
    else
      settings_file="${config.xdg.configHome}/obsidian/${obsidianProfileId}.json"
      mkdir -p "$(dirname "$settings_file")"
      settings_tmp="$(mktemp "$settings_file.XXXXXX")"
      trap 'rm -f "$settings_tmp"' EXIT

      if [ -e "$settings_file" ]; then
        ${pkgs.jq}/bin/jq -s '
          .[0] as $current
          | .[1] as $managed
          | ($current * ($managed | del(.appearance)))
          | .appearance = (($current.appearance // {}) * ($managed.appearance // {}))
        ' "$settings_file" ${obsidianProfileSettingsFile} > "$settings_tmp"
      else
        ${pkgs.jq}/bin/jq '.' ${obsidianProfileSettingsFile} > "$settings_tmp"
      fi

      chmod 0644 "$settings_tmp"
      mv "$settings_tmp" "$settings_file"
      trap - EXIT
    fi
  '';
}
