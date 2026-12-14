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
