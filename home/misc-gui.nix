{
  pkgs,
  lib,
  config,
  osConfig,
  inputs,
  ...
}:
let
  configure-gtk = pkgs.writeTextFile {
    name = "configure-gtk";
    destination = "/bin/configure-gtk";
    executable = true;
    text =
      let
        schema = pkgs.gsettings-desktop-schemas;
        datadir = "${schema}/share/gsettings-schemas/${schema.name}";
      in
      ''
        export XDG_DATA_DIRS=${datadir}:$XDG_DATA_DIRS
        gnome_schema=org.gnome.desktop.interface
        ${pkgs.glib}/bin/gsettings set $gnome_schema gtk-theme 'Breeze-Dark'
        ${pkgs.glib}/bin/gsettings set $gnome_schema color-scheme 'prefer-dark'
        ${pkgs.glib}/bin/gsettings set $gnome_schema font-name '${config.variables.font_propo.family} ${toString config.variables.font_propo.size}'
      '';
  };
  recordCmd = pkgs.writeShellScript "record.sh" ''
    if [ -f "$HOME/.rec.pid" ]
    then
      rec_pid="$(cat "$HOME/.rec.pid")"
      kill -INT "$rec_pid"
      wait "$rec_pid"
      rm "$HOME/.rec.pid"
    else
      export GST_PLUGIN_SYSTEM_PATH_1_0="${
        lib.makeSearchPathOutput "lib" "lib/gstreamer-1.0" [
          pkgs.gst_all_1.gstreamer
          pkgs.gst_all_1.gst-plugins-base
          pkgs.gst_all_1.gst-plugins-good
        ]
      }"
      export PATH="${
        lib.makeBinPath [
          pkgs.gst_all_1.gstreamer
          pkgs.pulseaudio
        ]
      }:$PATH"
      mkdir -p "$HOME/Audio"
      rec_path="$HOME/Audio/recording_$(date +%Y-%m-%d_%H-%M-%S).wav"
      gst-launch-1.0 -e audiomixer name=mixer ! queue ! audioconvert ! wavenc ! filesink location="$rec_path" pulsesrc device="$(pactl get-default-source)" ! queue ! audioconvert ! mixer.  pulsesrc device="$(pactl get-default-sink).monitor" ! queue ! audioconvert ! mixer. &
      rec_pid="$!"
      echo -n "$rec_pid" > "$HOME/.rec.pid"
    fi
  '';
  programs = lib.mapAttrsToList (
    name: exec:
    pkgs.writeShellScriptBin name ''
      exec ${exec} "$@"
    ''
  ) config.variables.programs;
  services-cmds = map (
    group:
    pkgs.writeScriptBin "service-group-${group}" ''
      #!${config.variables.shell}
      source "${config.variables.shellRc}"
      export WAYLAND_DISPLAY=wayland-1
      export DISPLAY=:0
      ${pkgs.dbus}/bin/dbus-update-activation-environment WAYLAND_DISPLAY DISPLAY
      ${pkgs.systemd}/bin/systemctl --user import-environment DISPLAY WAYLAND_DISPLAY
      ${lib.concatMapStringsSep "\n" (
        s: ''{ sleep ${toString s.delay} && systemctl --user "$1" "${s.name}"; } &''
      ) config.variables.services}
      wait
    ''
  ) (map (s: s.group) config.variables.services);
  nur = import inputs.nur {
    nurpkgs = pkgs;
    inherit pkgs;
  };
in
{
  config = {
    nixpkgs.overlays = [
      (final: prev: {
        sway-workspace = pkgs.callPackage ../nixes/sway-workspace.nix { };
        sway-scratchpad = pkgs.callPackage ../nixes/sway-scratchpad.nix { };
        sway-wsshare = pkgs.callPackage ../nixes/sway-wsshare/default.nix { };
        thorium = pkgs.callPackage ../nixes/thorium.nix { };
        swiftpoint = pkgs.callPackage ../nixes/swiftpoint.nix { };
        # logseq = pkgs.callPackage ../nixes/logseq.nix { };
        cinny-desktop = pkgs.callPackage ../nixes/cinny-desktop.nix { pkgs = prev; };
        mpv = prev.mpv.override {
          scripts = [ prev.mpvScripts.mpris ];
        };
        element-desktop = pkgs.callPackage ../nixes/element-desktop.nix { pkgs = prev; };
        movemaster = pkgs.callPackage ../nixes/movemaster.nix { };
        creality-print = pkgs.callPackage ../nixes/creality-print.nix { };
        configure-gtk = configure-gtk;
        recordCmd = recordCmd;
        t3code = pkgs.callPackage ../nixes/t3code.nix { };
        joplin-desktop = pkgs.callPackage ../nixes/joplin { pkgs = prev; };
        # joplin-desktop = prev.joplin-desktop.override { electron = prev.electron_43; };
      })
    ];
    home.file = {
      default-cursor = {
        source = "${config.gtk.cursorTheme.package}/share/icons/${config.gtk.cursorTheme.name}";
        target = ".icons/default";
      };
    };

    xdg = {
      enable = true;
      autostart = {
        enable = true;
        entries = lib.optionals osConfig.services.netbird.ui.enable [ "${osConfig.services.netbird.ui.package}/share/applications/netbird.desktop" ];
      };
      mime.enable = true;
      mimeApps = {
        enable = true;
        defaultApplications = {
          "x-scheme-handler/https" = [ "browser.desktop" ];
          "x-scheme-handler/http" = [ "browser.desktop" ];
          "x-scheme-handler/file" = [ "browser.desktop" ];
          "application/pdf" = [ "browser.desktop" ];
        };
      };
      desktopEntries = {
        browser = {
          name = "Web Browser";
          genericName = "Web Browser";
          exec = "${config.variables.profileDir}/bin/browser %U";
          terminal = false;
          categories = [
            "Application"
            "Network"
            "WebBrowser"
          ];
          mimeType = [
            "x-scheme-handler/https"
            "x-scheme-handler/http"
            "x-scheme-handler/file"
            "application/pdf"
          ];
        };
      };
      configFile."nixpkgs/config.nix".source = ../dotfiles/nixpkgs-config.nix;
    };

    services.gnome-keyring = {
      enable = true;
    };

    fonts.fontconfig.enable = true;
    home.packages = [
      pkgs.font-awesome
      config.variables.font_propo.package
      config.variables.font_mono.package
      pkgs.noto-fonts-color-emoji
    ]
    ++ services-cmds
    ++ programs;

    home.sessionVariables = {
      QT_QPA_PLATFORM = "wayland";
      QT_WAYLAND_DISABLE_WINDOWDECORATION = "1";
      _JAVA_AWT_WM_NONREPARENTING = "1";
      MOZ_ENABLE_WAYLAND = "1";
      NIXOS_OZONE_WL = "1";
      XDG_CURRENT_DESKTOP = config.variables.graphical.name;
    };

    gtk = {
      enable = true;
      font = {
        package = config.variables.font_propo.package;
        name = config.variables.font_propo.family;
        size = builtins.floor config.variables.font_propo.size;
      };
      iconTheme = {
        name = "breeze-dark";
        package = pkgs.kdePackages.breeze-icons;
      };
      theme = {
        name = "Breeze-Dark";
        package = pkgs.kdePackages.breeze-gtk;
      };
      cursorTheme = {
        name = "Vanilla-DMZ";
        package = pkgs.vanilla-dmz;
        size = 16;
      };
      gtk4.theme = config.gtk.theme;
    };

    qt = {
      enable = true;
      platformTheme.name = "adwaita";
      qt6ctSettings = {
        Fonts = {
          fixed = "\"${config.variables.font_mono.family},${toString config.variables.font_mono.size}\"";
          general = "\"${config.variables.font_propo.family},${toString config.variables.font_propo.size}\"";
        };
      };
      qt5ctSettings = {
        Fonts = {
          fixed = "\"${config.variables.font_mono.family},${toString config.variables.font_mono.size}\"";
          general = "\"${config.variables.font_propo.family},${toString config.variables.font_propo.size}\"";
        };
      };
    };

    programs.chromium = {
      package = pkgs.ungoogled-chromium;
      commandLineArgs = [ "--enable-features=UseOzonePlatform" "--ozone-platform=wayland" "--disable-features=ExtensionManifestV2Unsupported"];
      dictionaries = [
        pkgs.hunspellDictsChromium.en_US
      ];
      extensions =
        let
          adn = import ../nixes/adnauseam.nix { inherit pkgs; };
        in
        [
          # { id = "cjpalhdlnbpafiamejdnhcphjbkeiagm"; } # ublock origin
          # { id = "ddkjiahejlhfcafbddmgiahcphecmpfh"; } # ublock origin lite
          # { id = "gcbommkclmclpchllfjekcdonpmejbdp"; } # https everywhere
          { id = "oboonakemofpalcgghocfoadofidjkkk"; } # keepassxc
          # { id = "clpapnmmlmecieknddelobgikompchkk"; } # disable automatic gain control
          adn
        ];
    };

    programs.firefox = {
      configPath = "${config.home.homeDirectory}/.mozilla/firefox";
      profiles = {
        default = {
          extensions.packages = with nur.repos.rycee.firefox-addons; [
            keepassxc-browser
            multi-account-containers
            adnauseam
          ];
          settings = {
            "general.smoothScroll" = false;
            "toolkit.legacyUserProfileCustomizations.stylesheets" = true;
            "ui.textScaleFactor" = 90;
            "browser.tabs.drawInTitlebar" = false;
            "browser.toolbars.bookmarks.visibility" = "never";
            "browser.startup.page" = 3;

            "sidebar.verticalTabs" = true;
            "sidebar.visibility" = "expand-on-hover";
            "sidebar.animation.expand-on-hover.delay-duration-ms" = 50;
            "sidebar.animation.expand-on-hover.duration-ms" = 150;

            # Firefox about:config privacy settings
            "privacy.fingerprintingProtection" = true;  # Enables Firefox’s newer fingerprinting protections
            "privacy.resistFingerprinting" = false;  # alternatively set this true for stronger fingerprint resistance, might be problematic for regular browser usage

            "privacy.fingerprintingProtection.pbmode" = false;
            "privacy.resistFingerprinting.pbmode" = true;  # use stronger fingerprint resistance for private browsing

            "privacy.trackingprotection.enabled" = true;  # Enables tracking protection in normal browsing
            "privacy.trackingprotection.pbmode.enabled" = true;
            "privacy.trackingprotection.emailtracking.enabled" = true;  # Blocks known email-tracking resources
            "dom.security.https_only_mode" = true;  # Forces HTTPS where possible
            "dom.security.https_only_mode_pbm" = true;
            "network.http.referer.XOriginTrimmingPolicy" = 2;  # For cross-origin requests, sends only the origin rather than the full referring URL
            "browser.send_pings" = false;  # Disables hyperlink auditing/ping requests
          };
          userChrome = ''
            * {
              font-size: ${toString config.variables.font_propo.size}pt !important;
            }
          '';
        };
      };
    };

    programs.keepassxc = {
      enable = true;
      autostart = true;
      settings = {
        Browser = {
          Enabled = true;
          UpdateBinaryPath = false;
        };
        GUI = {
          AdvancedSettings = true;
          ApplicationTheme = "dark";
          CompactMode = true;
          HidePasswords = true;
          ShowTrayIcon = true;
        };
        SSHAgent = {
          Enabled = false;
        };
        PasswordGenerator = {
          EASCII = false;
          Length = 16;
          Logograms = true;
          SpecialChars = true;
        };
        Security = {
          LockDatabaseIdleSeconds = 3600;
          LockDatabaseScreenLock = true;
        };
      };
    };
  };
}
