{
  pkgs,
  lib,
  config,
  inputs,
  ...
}:
let
  nirimapConfigFile = pkgs.writeText "nirimap.toml" ''
    [display]
    height = 100                # Per-workspace row height in pixels
                                # "current" mode: whole widget height
                                # "all" mode: height of a single workspace row
    max_width_percent = 0.5     # Maximum width as fraction of screen (0.0 - 1.0)
    max_height_percent = 0.8    # Maximum height as fraction of screen ("all" mode)
    anchor = "center"        # Position: top-left, top-center, top-right,
                                #           bottom-left, bottom-center, bottom-right, center
    margin_x = 10               # Horizontal margin from edge
    margin_y = 10               # Vertical margin from edge
    workspace_mode = "current"      # "all"     - stack every workspace vertically (default)
                                # "current" - show only the active workspace

    [appearance]
    background = "#1e1e2e"    # Background color (hex)
    window_color = "#45475a"  # Default window rectangle color
    focused_color = "#89b4fa" # Focused window highlight
    border_color = "#6c7086"  # Window border color
    border_width = 1            # Window border thickness
    border_radius = 2           # Corner radius for window rectangles
    gap = 2                     # Gap between windows (in minimap pixels)
    background_opacity = 0.0    # Background opacity (0.0 = transparent, 1.0 = opaque)
                                # Applies in both "current" and "all" modes
    window_opacity = 0.7        # Fill opacity for unfocused windows (0 = outlines only)
    focused_opacity = 1.0       # Fill opacity for the focused window
    workspace_gap = 4                           # Vertical gap between stacked workspaces ("all" mode)
    active_workspace_border_color = "#89b4fa"   # Highlight border for the active workspace ("all" mode)
    active_workspace_border_width = 2           # Highlight border thickness ("all" mode)

    [labels]
    enabled = false           # Draw text labels on window rectangles
    content = "title"         # What to show: "title", "app-id", "app-id-title", "none"
    font_family = "Sans"      # Font family name
    font_size = 10            # Font size in pixels
    font_weight = "normal"    # "normal" or "bold"
    font_style = "normal"     # "normal" or "italic"
    color = "#cdd6f4"         # Text color
    focused_color = "#1e1e2e" # Text color on the focused window
    position = "center"       # Anchor within the window rectangle: center, top-left,
                              # top-center, top-right, bottom-left, bottom-center, bottom-right
    padding = 2               # Inner padding between label and window edge
    min_window_size = 30      # Skip labels on rectangles smaller than this (minimap pixels)
    shadow = false            # Dark drop shadow behind text for legibility

    [icons]
    enabled = true            # Draw application icons on window rectangles
    size = "auto"             # "auto" (scales with the rectangle) or explicit pixels, e.g. 16
    position = "center"       # Anchor within the window rectangle (same options as labels)
    opacity = 1.0             # Icon opacity (0.0 - 1.0)
    # theme_override = "Papirus" # GTK icon theme name (defaults to system theme)
    min_window_size = 16      # Skip icons on rectangles smaller than this (minimap pixels)

    [behavior]
    show_on_overview = false        # Keep visible in Niri overview mode (not yet implemented)
    always_visible = false          # Always show minimap (false = only on events)
    hide_timeout_ms = 500         # Milliseconds before hiding after an event
    show_for_floating_windows = false # Surface the minimap for floating-window events
                                      # (focus to/from a floating window, floating window
                                      # spawn). Off by default — floating windows aren't
                                      # drawn on the minimap, so popup activity would
                                      # otherwise flash it on/off.
  '';

  niriSidebarConfigFile = pkgs.writeText "niri-sidebar.toml" ''
    [geometry]
    # Width of the sidebar in pixels
    width = 500
    # Height of the sidebar windows
    height = 280
    # Gap between windows in the stack
    gap = 10

    [margins]
    # Margins are default to 0 if left out
    # Space from the top of the screen
    top = 10
    # Space from the right edge of the screen
    right = 10
    # Space from the left edge of the screen
    left = 10
    # Space from the bottom of the screen
    bottom = 50

    [interaction]
    # Where to put the sidebar, can be "left", "right", "top" or "bottom"
    # Defaults to "right"
    position = "right"
    # Width of windows when sidebar is hidden in pixels
    peek = 10
    # Width of window when sidebar is hidden but window is focused in pixels
    # set this equal to peek to disable this feature
    # set this equal to sidebar_width + offset_right to make focused windows "unhide"
    # Optional and defaults to peek if ommitted
    focus_peek = 510
    # Whether the sidebar should follow if you switch workspaces
    sticky = true
    # If set, sticky sidebar movement only follows workspaces on this output.
    # Leave empty to follow the focused workspace on any output.
    sticky_output = "${(builtins.head config.variables.outputs).output}"

    # all fields are optional if not given a default from other configs will be used
    [[window_rule]]
    title = "^Picture in picture$"  # if not set will match no matter the title
    auto_add = true  # defaults to false

    [[window_rule]]
    app_id = "firefox"  # if not set will match all app_id's
    title = "^Picture-in-Picture$"  # if not set will match no matter the title
    auto_add = true  # defaults to false
  '';

  niriPipConfigFile = pkgs.writeText "niri-pip.toml" ''
    [general]
    enabled = true
    auto_detect = true
    follow_workspace = true
    # follow-workspace | follow-focused-output | stay-on-output
    # Multi-monitor modes other than follow-workspace are advanced modes; validate on your multi-monitor setup.
    follow_mode = "stay-on-output"
    remember_geometry = true
    detection_threshold = 100
    restore_layout_on_unpin = true
    action_suppression_ms = 650
    workspace_debounce_ms = 75
    # Restore pre-PiP focus only when a newly mapped PiP stole it within this window.
    focus_restore_window_ms = 500

    [pip]
    # top-left | top-right | bottom-left | bottom-right | center
    position = "bottom-right"
    # remember learns external/manual geometry changes; fixed keeps configured placement.
    position_mode = "fixed"
    # Used when profile = "custom". Built-ins: tiny=320x180, small=384x216, medium=480x270, large=640x360, cinema=960x540.
    profile = "medium"
    width = 480
    height = 270
    gap = 18
    # niri-pip intentionally rejects true: management should not steal keyboard focus.
    steal_focus = false
    # Keep the observed PiP aspect ratio while targeting roughly the profile area.
    preserve_aspect_ratio = true

    # Universal overlay defaults for arbitrary focused windows.
    [overlay]
    position = "bottom-right"
    width = 520
    height = 340
    follow_workspace = true
    follow_mode = "stay-on-output"

    # Temporary enlarged view. Peek never overwrites remembered/base geometry.
    [peek]
    position = "center"
    width = 960
    height = 540

    # Hide ordinary windows on a guarded service workspace while the app keeps running.
    # The table keeps its historical [minimize] name for v0.3.0 config compatibility.
    [minimize]
    enabled = true
    scratchpad_name = "niri-pip:scratchpad"
    restore_focus = true

    # Optional named overlay profiles. Use with:
    #   niripip overlay --profile study
    [profiles.study]
    position = "top-right"
    width = 700
    height = 420
    follow_workspace = true
    follow_mode = "follow-workspace"

    [profiles.call]
    position = "top-right"
    width = 420
    height = 420
    follow_workspace = true
    follow_mode = "follow-focused-output"

    [profiles.monitor]
    position = "bottom-left"
    width = 560
    height = 360
    follow_workspace = true
    follow_mode = "follow-workspace"

    # Safe insets used by the position approximation. Niri's move action is relative to its
    # working area, but the calculated working-area rectangle is not exposed by Niri IPC.
    # iNiR layer-shell exclusive zones are normally already part of Niri's working area; keep
    # these values small unless your bar/dock overlaps floating windows.
    [margins]
    top = 18
    right = 18
    bottom = 18
    left = 18

    # These switches gate the matching built-in browser-specific detectors. The generic PiP
    # title detector remains active; remove/override it if you want title-only matching disabled.
    [browsers]
    chromium = true
    firefox = true
    brave = true
    vivaldi = true
    edge = true

    # Highest eligible detector score above general.detection_threshold wins.
    # Regex/size/floating fields are required constraints when specified. Bonus fields add
    # score after all constraints match.

    # Chromium/xwayland-satellite case observed in the target environment:
    # title="Picture in picture", app-id="".
    [[detectors]]
    name = "chromium-empty-app-id"
    action = "pip"
    title_regex = "(?i)^picture(?:[ -]?in[ -]?)picture$"
    app_id_regex = "^$"
    score = 155
    compact_bonus = 10
    aspect_16_9_bonus = 10
    empty_app_id_bonus = 20
    new_window_bonus = 5

    # Niri's own documentation uses firefox + Picture-in-Picture as its PiP rule example.
    [[detectors]]
    name = "firefox-pip"
    action = "pip"
    title_regex = "(?i)^picture-in-picture$"
    app_id_regex = "(?i)^(firefox|org\\.mozilla\\.firefox)$"
    score = 150
    compact_bonus = 10
    aspect_16_9_bonus = 10
    new_window_bonus = 5

    [[detectors]]
    name = "chromium-family-pip"
    action = "pip"
    title_regex = "(?i)^picture(?:[ -]?in[ -]?)picture$"
    app_id_regex = "(?i)(chrome|chromium|brave|vivaldi|edge)"
    score = 145
    compact_bonus = 10
    aspect_16_9_bonus = 10
    new_window_bonus = 5

    # Conservative fallback for PiP windows whose browser identity is unavailable through IPC.
    [[detectors]]
    name = "generic-pip-title"
    action = "pip"
    title_regex = "(?i)^picture(?:[ -]?in[ -]?)picture$"
    max_width = 1280
    max_height = 900
    score = 105
    compact_bonus = 5
    aspect_16_9_bonus = 5

    # Example custom detector:
    # [[detectors]]
    # name = "my-localized-pip"
    # action = "pip"
    # title_regex = "(?i)^картинка в картинке$"
    # max_width = 1280
    # max_height = 900
    # score = 130

    [logging]
    level = "info"
  '';

  niriWorkspaceOrderSh = name: id: pkgs.writeShellScript "niri-workspace-order" ''
    set -o pipefail
    ${config.programs.niri.package}/bin/niri msg --json event-stream \
      | ${pkgs.jq}/bin/jq -r --unbuffered \
          '.WorkspacesChanged.workspaces[]? | select(.name == "${name}" and .idx != ${toString id}) | .name' \
      | ${pkgs.findutils}/bin/xargs -r -I{} \
          ${config.programs.niri.package}/bin/niri msg action move-workspace-to-index ${toString id} --reference '{}'
  '';

  xwayland-satellite = pkgs.xwayland-satellite-unstable;
in
{
  imports = [ inputs.noctalia.homeModules.default inputs.niri.homeModules.niri ];
  config = lib.mkMerge [
    {
      nixpkgs.overlays = [
        inputs.niri.overlays.niri
        (final: prev: {
          niri-sidebar = prev.callPackage ../nixes/niri-sidebar.nix { };
          nirimap = prev.callPackage ../nixes/nirimap.nix { };
          niri-switcher = prev.callPackage ../nixes/niri-switcher { niri = config.programs.niri.package; };
          niri-pip = prev.callPackage ../nixes/niri-pip.nix { };
          annotate-screenshot = prev.callPackage ../nixes/annotate-screenshot {
            niri = config.programs.niri.package;
          };
          noctalia = inputs.noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default;
        })
      ];

      xdg.portal = {
        enable = true;
        config = {
          common.default = "niri";
          niri = {
            default = ["gnome" "gtk"];
            "org.freedesktop.impl.portal.Access" = ["gtk"];
            "org.freedesktop.impl.portal.Notification" = ["gtk"];
            "org.freedesktop.impl.portal.OpenURI" = ["gtk"];
            "org.freedesktop.impl.portal.FileChooser" = ["gtk"];
            "org.freedesktop.impl.portal.Secret" = ["gnome-keyring"];
          };
        };
        extraPortals = [ pkgs.xdg-desktop-portal-gtk pkgs.xdg-desktop-portal-gnome ];
      };

      home.file = {
        ".config/niri-sidebar/config.toml" = lib.mkIf (config.variables?niri-sidebar && config.variables.niri-sidebar) { source = niriSidebarConfigFile; };
        ".config/nirimap/config.toml" = lib.mkIf (config.variables?nirimap && config.variables.nirimap) { source = nirimapConfigFile; };
        ".config/niri-pip/config.toml" = lib.mkIf (config.variables?niri-pip && config.variables.niri-pip) { source = niriPipConfigFile; };
      };

      home.packages = [ xwayland-satellite ] ++ (with pkgs; [
        noctalia
        bluez
        brightnessctl
        cava
        cliphist
        coreutils
        ddcutil
        file
        findutils
        gpu-screen-recorder
        libnotify
        matugen
        networkmanager
        wl-clipboard
        wlsunset
      ]);

      programs.niri.enable = true;
      programs.niri.package = pkgs.niri-unstable;
      programs.niri.config =
        let
          noctalia = "${pkgs.noctalia}/bin/noctalia";
        in
        ''
          input {
              keyboard {
                  xkb {
                      // You can set rules, model, layout, variant and options.
                      // For more information, see xkeyboard-config(7).

                      // For example:
                      // layout "us,ru"
                      // options "grp:win_space_toggle,compose:ralt,ctrl:nocaps"

                      options "caps:escape_shifted_capslock"
                  }

                  // You can set the keyboard repeat parameters. The defaults match wlroots and sway.
                  // Delay is in milliseconds before the repeat starts. Rate is in characters per second.
                  // repeat-delay 600
                  // repeat-rate 25

                  // Niri can remember the keyboard layout globally (the default) or per-window.
                  // - "global" - layout change is global for all windows.
                  // - "window" - layout is tracked for each window individually.
                  // track-layout "global"
              }

              // Next sections include libinput settings.
              // Omitting settings disables them, or leaves them at their default values.
              touchpad {
                  // tap
                  // dwt
                  // natural-scroll
                  accel-speed 0.2
                  // accel-profile "flat"
                  // tap-button-map "left-middle-right"
              }

              mouse {
                  // natural-scroll
                  accel-speed 0.2
                  accel-profile "flat"
              }
              focus-follows-mouse max-scroll-amount="0%"

              tablet {
                  // Set the name of the output (see below) which the tablet will map to.
                  // If this is unset or the output doesn't exist, the tablet maps to one of the
                  // existing outputs.
                  // map-to-output "eDP-1"
              }

              // By default, niri will take over the power button to make it sleep
              // instead of power off.
              // Uncomment this if you would like to configure the power button elsewhere
              // (i.e. logind.conf).
              // disable-power-key-handling

              trackpoint {
                  accel-speed -0.35
                  accel-profile "adaptive"
              }
          }

          // You can configure outputs by their name, which you can find
          // by running `niri msg outputs` while inside a niri instance.
          // The built-in laptop monitor is usually called "eDP-1".
          // Remember to uncommend the node by removing "/-"!
          /-output "eDP-1" {
              // Uncomment this line to disable this output.
              // off

              // Scale is a floating-point number, but at the moment only integer values work.
              scale 2.0

              // Resolution and, optionally, refresh rate of the output.
              // The format is "<width>x<height>" or "<width>x<height>@<refresh rate>".
              // If the refresh rate is omitted, niri will pick the highest refresh rate
              // for the resolution.
              // If the mode is omitted altogether or is invalid, niri will pick one automatically.
              // Run `niri msg outputs` while inside a niri instance to list all outputs and their modes.
              mode "1920x1080@144"

              // Position of the output in the global coordinate space.
              // This affects directional monitor actions like "focus-monitor-left", and cursor movement.
              // The cursor can only move between directly adjacent outputs.
              // Output scale has to be taken into account for positioning:
              // outputs are sized in logical, or scaled, pixels.
              // For example, a 3840×2160 output with scale 2.0 will have a logical size of 1920×1080,
              // so to put another output directly adjacent to it on the right, set its x to 1920.
              // It the position is unset or results in an overlap, the output is instead placed
              // automatically.
              position x=1280 y=0
          }

          ${lib.concatMapStringsSep "\n" (o: ''
            output "${o.output}" {
              scale ${toString o.scale}
              ${if o.mode == null then "" else "mode \"${o.mode}\""}
              ${
                let
                  pos = lib.splitString "," o.position;
                  x = builtins.elemAt pos 0;
                  y = builtins.elemAt pos 1;
                in
                ''
                  position x=${x} y=${y}
                ''
              }
              ${if o ? vrr && o.vrr then "variable-refresh-rate" else ""}
            }
          '') config.variables.outputs}

          workspace "first" {
            ${lib.concatMapStringsSep "\n" (o: ''
              open-on-output "${o.output}"
            '') config.variables.outputs}
          }
          window-rule {
            match app-id="org.keepassxc.KeePassXC"
            match app-id="Logseq"
            match app-id="logseq-og"
            match app-id="standard-notes"
            match app-id="appimagekit-joplin"
            open-on-workspace "first"
          }

          workspace "second" {
            ${lib.concatMapStringsSep "\n" (o: ''
              open-on-output "${o.output}"
            '') config.variables.outputs}
          }
          window-rule {
            match app-id="chromium-browser"
            match app-id="thorium-browser"
            match app-id="firefox"
            match app-id="slack"
            match app-id="zen"
            open-on-workspace "second"
          }

          window-rule {
              match app-id="org.keepassxc.KeePassXC"
              match app-id="Logseq"
              match app-id="logseq-og"
              match app-id="slack"
              match app-id="standard-notes"
              match app-id="appimagekit-joplin"
              block-out-from "screencast"
          }

          window-rule {
              draw-border-with-background true
              geometry-corner-radius 10
              clip-to-geometry true
          }

          window-rule {
              match is-floating=true
              min-width 100
              min-height 100
          }

          // Floating Noctalia settings window.
          window-rule {
              match app-id="dev.noctalia.Noctalia"
              open-floating true
              default-column-width { fixed 1080; }
              default-window-height { fixed 920; }
          }

          window-rule {
              match is-window-cast-target=true
              focus-ring {
                  active-color "#f38ba8"
                  inactive-color "#7d0d2d"
              }
              tab-indicator {
                  active-color "#f38ba8"
                  inactive-color "#7d0d2d"
              }
          }


          layout {
              // You can change how the focus ring looks.
              focus-ring {
                  // Uncomment this line to disable the focus ring.
                  // off

                  // How many logical pixels the ring extends out from the windows.
                  width 3

                  // Color of the ring on the active monitor: red, green, blue, alpha.
                  // active-color 127 200 255 255

                  // Color of the ring on inactive monitors: red, green, blue, alpha.
                  // inactive-color 80 80 80 255

                  active-color 255 255 255 100
                  inactive-color 80 80 80 100
              }

              // You can also add a border. It's similar to the focus ring, but always visible.
              border {
                  // The settings are the same as for the focus ring.
                  // If you enable the border, you probably want to disable the focus ring.
                  off

                  width 1
                  active-color 127 200 255 255
                  inactive-color 80 80 80 255
              }

              // You can customize the widths that "switch-preset-column-width" (Mod+R) toggles between.
              preset-column-widths {
                  // Proportion sets the width as a fraction of the output width, taking gaps into account.
                  // For example, you can perfectly fit four windows sized "proportion 0.25" on an output.
                  // The default preset widths are 1/3, 1/2 and 2/3 of the output.
                  proportion 0.3332
                  proportion 0.6667
                  proportion 1.0

                  // Fixed sets the width in logical pixels exactly.
                  // fixed 1920
              }

              // You can change the default width of the new windows.
              default-column-width { proportion 1.0; }
              // If you leave the brackets empty, the windows themselves will decide their initial width.
              // default-column-width {}

              // Set gaps around windows in logical pixels.
              gaps 7

              // Struts shrink the area occupied by windows, similarly to layer-shell panels.
              // You can think of them as a kind of outer gaps. They are set in logical pixels.
              // Left and right struts will cause the next window to the side to always be visible.
              // Top and bottom struts will simply add outer gaps in addition to the area occupied by
              // layer-shell panels and regular gaps.
              struts {
                  left 18
                  right 18
                  top 0
                  bottom 0
              }

              // When to center a column when changing focus, options are:
              // - "never", default behavior, focusing an off-screen column will keep at the left
              //   or right edge of the screen.
              // - "on-overflow", focusing a column will center it if it doesn't fit
              //   together with the previously focused column.
              // - "always", the focused column will always be centered.
              // center-focused-column "on-overflow"
          }

          animations {
            slowdown 0.75
          }

          // Add lines like this to spawn processes at startup.
          // Note that running niri as a session supports xdg-desktop-autostart,
          // which may be more convenient to use.
          spawn-at-startup "${pkgs.stdenv.shell}" "-c" "${pkgs.systemd}/bin/systemctl --user import-environment DISPLAY WAYLAND_DISPLAY XDG_RUNTIME_DIR"
          spawn-at-startup "${pkgs.stdenv.shell}" "-c" "${pkgs.dbus}/bin/dbus-update-activation-environment WAYLAND_DISPLAY DISPLAY XDG_RUNTIME_DIR"
          spawn-at-startup "${pkgs.configure-gtk}/bin/configure-gtk"
          spawn-at-startup "${pkgs.stdenv.shell}" "-c" "${config.variables.profileDir}/bin/service-group-always restart"
          // spawn-at-startup "${noctalia}"

          ${lib.concatMapStringsSep "\n" (i: ''
            spawn-at-startup "${pkgs.stdenv.shell}" "-c" "${i}"
          '') (pkgs.lib.optionals (config.variables ? startup) config.variables.startup)}

          cursor {
              // Change the theme and size of the cursor as well as set the
              // `XCURSOR_THEME` and `XCURSOR_SIZE` env variables.
              // xcursor-theme "default"
              // xcursor-size 24
          }

          // Uncomment this line to ask the clients to omit their client-side decorations if possible.
          // If the client will specifically ask for CSD, the request will be honored.
          // Additionally, clients will be informed that they are tiled, removing some rounded corners.
          prefer-no-csd

          // You can change the path where screenshots are saved.
          // A ~ at the front will be expanded to the home directory.
          // The path is formatted with strftime(3) to give you the screenshot date and time.
          screenshot-path "~/Pictures/Screenshots/Screenshot from %Y-%m-%d %H-%M-%S.png"

          // You can also set this to null to disable saving screenshots to disk.
          // screenshot-path null

          // Settings for the "Important Hotkeys" overlay.
          hotkey-overlay {
              // Uncomment this line if you don't want to see the hotkey help at niri startup.
              skip-at-startup
          }

          gestures {
              hot-corners {
                  off
              }
          }

          recent-windows {
              // off
              previews {
                  max-height 300
                  max-scale 0.5
              }

              highlight {
                  corner-radius 10
              }

              binds {
                  Super+Tab         { next-window scope="workspace"; }
                  Super+Shift+Tab   { previous-window scope="workspace"; }
              }
          }

          xwayland-satellite {
              path "${xwayland-satellite}/bin/xwayland-satellite"
          }

          binds {
              // Keys consist of modifiers separated by + signs, followed by an XKB key name
              // in the end. To find an XKB name for a particular key, you may use a program
              // like wev.
              //
              // "Mod" is a special modifier equal to Super when running on a TTY, and to Alt
              // when running as a winit window.

              // Mod-Shift-/, which is usually the same as Mod-?,
              // shows a list of important hotkeys.
              Super+Shift+Slash { show-hotkey-overlay; }

              // Suggested binds for running programs: terminal, app launcher, screen locker.
              Ctrl+Alt+T { spawn-sh "${config.variables.programs.terminal}"; }
              Ctrl+Alt+H { spawn-sh "${config.variables.programs.filemanager}"; }
              Super+Space { spawn-sh "${noctalia} msg panel-toggle launcher"; }
              Ctrl+Alt+Space { spawn-sh "${noctalia} msg panel-toggle launcher"; }
              Ctrl+Alt+L { spawn "${config.variables.lockscreen}"; }
              Super+L { spawn "${config.variables.lockscreen}"; }
              Ctrl+Alt+Delete { spawn-sh "${noctalia} msg panel-toggle session"; }
              Ctrl+Alt+N { spawn-sh "${noctalia} msg panel-toggle control-center notifications"; }

              XF86AudioRaiseVolume { spawn-sh "${noctalia} msg volume-up"; }
              XF86AudioLowerVolume { spawn-sh "${noctalia} msg volume-down"; }
              XF86AudioMute allow-when-locked=true { spawn-sh "${noctalia} msg volume-mute"; }
              Shift+XF86AudioRaiseVolume { spawn-sh "${noctalia} msg mic-volume-up"; }
              Shift+XF86AudioLowerVolume { spawn-sh "${noctalia} msg mic-volume-down"; }
              Shift+XF86AudioMute allow-when-locked=true { spawn-sh "${noctalia} msg mic-mute"; }
              XF86AudioMicMute allow-when-locked=true { spawn-sh "${noctalia} msg mic-mute"; }
              XF86MonBrightnessUp { spawn-sh "${noctalia} msg brightness-up"; }
              XF86MonBrightnessDown { spawn-sh "${noctalia} msg brightness-down"; }
              XF86AudioPlay { spawn-sh "${noctalia} msg media toggle"; }
              XF86AudioNext { spawn-sh "${noctalia} msg media next"; }
              XF86AudioPrev { spawn-sh "${noctalia} msg media previous"; }

              // F12 {
              //   spawn-sh "${pkgs.kitty}/bin/kitten quick-access-terminal -o lines=50 -o background_opacity=0.95 -o focus_policy=on-demand -o output_name=${(lib.head config.variables.outputs).output} --detach kitten run-shell && niri msg action focus-monitor ${(lib.head config.variables.outputs).output}";
              // }
              // XF86AudioMedia {
              //   spawn-sh "${pkgs.kitty}/bin/kitten quick-access-terminal -o lines=50 -o background_opacity=0.95 -o focus_policy=on-demand -o output_name=${(lib.head config.variables.outputs).output} --detach kitten run-shell && niri msg action focus-monitor ${(lib.head config.variables.outputs).output}";
              // }

              Super+K { close-window; }
              Super+Shift+K { spawn-sh "${pkgs.coreutils}/bin/kill -9 $(niri msg -j focused-window | jq -r \".pid\")"; }

              Super+Left  { focus-column-left; }
              Super+Down  { focus-window-down; }
              Super+Up    { focus-window-up; }
              Super+Right { focus-column-right; }

              Ctrl+Alt+Left  { focus-column-left; }
              Ctrl+Alt+Right { focus-column-right; }
              Ctrl+Alt+Shift+Left  { move-column-left; }
              Ctrl+Alt+Shift+Right { move-column-right; }

              Super+Shift+Left  { move-column-left; }
              Super+Shift+Down  { move-window-down; }
              Super+Shift+Up    { move-window-up; }
              Super+Shift+Right { move-column-right; }

              // Alternative commands that move across workspaces when reaching
              // the first or last window in a column.
              // Mod+J     { focus-window-or-workspace-down; }
              // Mod+K     { focus-window-or-workspace-up; }
              // Mod+Ctrl+J     { move-window-down-or-to-workspace-down; }
              // Mod+Ctrl+K     { move-window-up-or-to-workspace-up; }

              Super+Home { focus-column-first; }
              Super+End  { focus-column-last; }
              Super+Shift+Home { move-column-to-first; }
              Super+Shift+End  { move-column-to-last; }

              Super+Ctrl+Left  { focus-monitor-left; }
              Super+Ctrl+Down  { focus-monitor-down; }
              Super+Ctrl+Up    { focus-monitor-up; }
              Super+Ctrl+Right { focus-monitor-right; }

              Ctrl+Alt+Page_Up  { focus-monitor-left; }
              Ctrl+Alt+Page_Down { focus-monitor-right; }
              Ctrl+Shift+Alt+Page_Up  { move-window-to-monitor-left; }
              Ctrl+Shift+Alt+Page_Down { move-window-to-monitor-right; }

              Super+Shift+Ctrl+Left  { move-window-to-monitor-left; }
              Super+Shift+Ctrl+Down  { move-window-to-monitor-down; }
              Super+Shift+Ctrl+Up    { move-window-to-monitor-up; }
              Super+Shift+Ctrl+Right { move-window-to-monitor-right; }

              ${if (config.variables?niri-switcher && config.variables.niri-switcher) then ''
                Ctrl+Alt+Up        { spawn "${pkgs.niri-switcher}/bin/niri-switcher" "focus-workspace-up"; }
                Ctrl+Alt+Down      { spawn "${pkgs.niri-switcher}/bin/niri-switcher" "focus-workspace-down"; }
              '' else ''
                Ctrl+Alt+Up        { focus-workspace-up; }
                Ctrl+Alt+Down      { focus-workspace-down; }
              ''}
              Ctrl+Alt+Shift+Up   { move-window-to-workspace-up; }
              Ctrl+Alt+Shift+Down { move-window-to-workspace-down; }

              Super+Comma  { consume-window-into-column; }
              Super+Period { expel-window-from-column; }

              Super+R { switch-preset-column-width; }
              Super+M { maximize-column; }
              Super+F { fullscreen-window; }

              // Finer width adjustments.
              // This command can also:
              // * set width in pixels: "1000"
              // * adjust width in pixels: "-5" or "+5"
              // * set width as a percentage of screen width: "25%"
              // * adjust width as a percentage of screen width: "-10%" or "+10%"
              // Pixel sizes use logical, or scaled, pixels. I.e. on an output with scale 2.0,
              // set-column-width "100" will make the column occupy 200 physical screen pixels.
              Super+Minus { set-column-width "-10%"; }
              Super+Equal { set-column-width "+10%"; }

              // Finer height adjustments when in column with other windows.
              Super+Ctrl+Minus { set-window-height "-10%"; }
              Super+Ctrl+Equal { set-window-height "+10%"; }

              // Actions to switch layouts.
              // Note: if you uncomment these, make sure you do NOT have
              // a matching layout switch hotkey configured in xkb options above.
              // Having both at once on the same hotkey will break the switching,
              // since it will switch twice upon pressing the hotkey (once by xkb, once by niri).
              // Mod+Space       { switch-layout "next"; }
              // Mod+Shift+Space { switch-layout "prev"; }

              Shift+Print { screenshot; }
              Alt+Print { spawn "${pkgs.annotate-screenshot}/bin/annotate-screenshot"; }

              Super+Shift+E { quit; }
              // Mod+Shift+P { power-off-monitors; }

              // Mod+Shift+Ctrl+T { toggle-debug-tint; }

              Super+P allow-when-locked=true { spawn "${config.variables.graphical.exec}" "msg" "output" "${(lib.head config.variables.outputs).output}" "on"; }
              Super+Shift+P { spawn "${config.variables.graphical.exec}" "msg" "output" "${(lib.head config.variables.outputs).output}" "off"; }

              Ctrl+Alt+C { spawn-sh "${pkgs.grim}/bin/grim -g \"$(${pkgs.slurp}/bin/slurp)\" - | ${pkgs.tesseract5}/bin/tesseract stdin stdout | ${pkgs.wl-clipboard}/bin/wl-copy"; }
              Super+C { spawn-sh "${noctalia} msg panel-toggle clipboard"; }
              Super+Shift+C { spawn-sh "${noctalia} msg clipboard-clear"; }
              // Ctrl+Alt+R { spawn-sh "${pkgs.recordCmd}"; }
              Ctrl+Alt+M { spawn-sh "${pkgs.wl-mirror}/bin/wl-mirror --fullscreen ${(lib.head config.variables.outputs).output}"; }
              Ctrl+Alt+Shift+M { spawn-sh "${pkgs.procps}/bin/pkill wl-mirror"; }

              Super+O repeat=false { toggle-overview; }
              Super+grave repeat=false { switch-focus-between-floating-and-tiling; }

              ${lib.optionalString (config.variables?niri-sidebar && config.variables.niri-sidebar) ''
              Super+S { spawn-sh "${pkgs.niri-sidebar}/bin/niri-sidebar toggle-window"; }
              Super+Shift+S { spawn-sh "${pkgs.niri-sidebar}/bin/niri-sidebar toggle-visibility"; }
              ''}

              Ctrl+Alt+S repeat=false { set-dynamic-cast-window; }
              Ctrl+Alt+Shift+S repeat=false { clear-dynamic-cast-target; }
          }

          // Settings for debugging. Not meant for normal use.
          // These can change or stop working at any point with little notice.
          debug {
              // Make niri take over its DBus services even if it's not running as a session.
              // Useful for testing screen recording changes without having to relogin.
              // The main niri instance will *not* currently take back the services; so you will
              // need to relogin in the end.
              // dbus-interfaces-in-non-session-instances

              // Wait until every frame is done rendering before handing it over to DRM.
              // wait-for-frame-completion-before-queueing

              // Enable direct scanout into overlay planes.
              // May cause frame drops during some animations on some hardware.
              // enable-overlay-planes

              // Disable the use of the cursor plane.
              // The cursor will be rendered together with the rest of the frame.
              // disable-cursor-plane

              // Slow down animations by this factor.
              // animation-slowdown 3.0

              // Override the DRM device that niri will use for all rendering.
              // render-drm-device "/dev/dri/renderD129"

              // Allows notification actions and window activation from Noctalia.
              honor-xdg-activation-with-invalid-serial
          }
        '';
      programs.noctalia = {
        enable = true;
        package = pkgs.noctalia;
        systemd.enable = true;

        settings = { # This may also be a string or path to a .toml file.
          shell = {
            animation = {
              enabled = true;
              speed = 2.0;
            };
            niri_overview_type_to_launch_enabled = true;
            avatar_path = "${config.variables.homeDir}/.face";
            date_format = "%A, %d.%m.%Y";
          };
          theme = {
            mode = "dark";
            source = "builtin";
            builtin = "Gruvbox";
            # wallpaper_scheme = "m3-rainbow";
          };
          wallpaper = {
            enabled = true;
          };
          location.auto_locate = true;
          lockscreen = {
            enabled = true;
            fingerprint = false;
            allow_empty_password = true;
            transition = [ "fade" ];
            transition_duration = 300;
            grace_period_seconds = 2;
          };
          bar = {
            order = ["main"];
            widgets = {
              enabled = false;
            };
            main = {
              enabled = true;
              position = "bottom";
              capsule = true;
              margin_ends = 0;
              margin_edge = 0;
              radius = 0;
              background_opacity = 0.9;
              thickness = 28;
              shadow = false;
              start = ["control-center" "sysmon" "workspaces" "active_window"];
              center = [];
              end = ["notifications" "caffeine" "clipboard" "network" "bluetooth" "volume" "brightness" "nightlight" "battery" "tray" "clock" "session"];
            };
          };
          widget.clock.format = "{:%R} - {:%a, %b %d, %Y}";
          widget.media.hide_when_no_media = true;
          nightlight.enabled = true;
          system.monitor.enabled = true;
          idle = {
            behavior_order = ["lock" "screen-off" "suspend"];
            pre_action_fade_seconds = 3.0;
            behavior = {
              lock = {
                enabled = true;
                timeout = 300;
                action = "command";
                command = "${config.variables.lockscreen}";
              };
              screen-off = {
                enabled = true;
                timeout = 500;
                action = "screen_off";
              };
              suspend = {
                enabled = true;
                timeout = 3600;
                action = "lock_and_suspend";
              };
            };
          };
          plugins = {
            source = {
              name = "official";
              kind = "git";
              location = "https://github.com/noctalia-dev/official-plugins";
              auto_update = true;
            };
            enabled = ["noctalia/screen_recorder"];
          };
          osd = {
            monitors = [ ((lib.head config.variables.outputs).output) ];
            kinds = {
              brightness = false;
            };
          };
        };
      };
      systemd.user.services.pre-sleep = {
        Unit = {
          Description = "Pre-sleep User Service";
          Before = [ "sleep.target" ];
        };
        Install.WantedBy = [ "sleep.target" ];
        Service = {
          Type = "simple";
          ExecStart = "${config.variables.lockscreen}";
        };
      };

      services.swayidle = {
        systemdTargets = [ config.variables.graphical.target ];
        events = {
          "before-sleep" = "${config.variables.lockscreen}";
          "after-resume" = "${config.variables.lockscreen}";
          "lock" = "${config.variables.lockscreen}";
          # { event = "after-resume"; command = lib.concatMapStringsSep "; " (o: ''${context.variables.graphical.exec} msg output ${o.output} on'') context.variables.outputs; }
          # { event = "unlock"; command = lib.concatMapStringsSep "; " (o: ''${context.variables.graphical.exec} msg output ${o.output} on'') context.variables.outputs; }
        };
        timeouts = lib.mkOverride 900 [
          {
            timeout = 100;
            command = "${pkgs.noctalia}/bin/noctalia msg brightness-down";
            resumeCommand = "${pkgs.noctalia}/bin/noctalia msg brightness-up";
          }
          {
            timeout = 120;
            command = "${config.variables.lockscreen}";
          }
          {
            timeout = 300;
            command = "${pkgs.noctalia}/bin/noctalia msg dpms-off";
            resumeCommand = "${pkgs.noctalia}/bin/noctalia msg dpms-on";
            # resumeCommand = lib.concatMapStringsSep "; " (o: ''${context.variables.graphical.exec} msg output ${o.output} on'') context.variables.outputs;
          }
          {
            timeout = 3600;
            command = "${pkgs.sleepCmd}/bin/systemctl-sleep";
          }
        ];
      };

      # systemd.user.services.swayidle.Service.Environment = [ "WAYLAND_DISPLAY=wayland-1" ];
      systemd.user.services.swayidle.Unit.ConditionEnvironment = lib.mkIf config.services.swayidle.enable (lib.mkForce [ ]);

      systemd.user.services.niri-sidebar = lib.mkIf (config.variables?niri-sidebar && config.variables.niri-sidebar) {
        Unit = {
          Description = "Niri-Sidebar User Service";
          After = [ config.variables.graphical.target ];
          X-Restart-Triggers = [ niriSidebarConfigFile ];
        };
        Install.WantedBy = [ config.variables.graphical.target ];
        Service = {
          Type = "simple";
          Restart = "on-failure";
          ExecStart = "${pkgs.niri-sidebar}/bin/niri-sidebar listen";
        };
      };
      systemd.user.services.nirimap = lib.mkIf (config.variables?nirimap && config.variables.nirimap) {
        Unit = {
          Description = "Nirimap User Service";
          After = [ config.variables.graphical.target ];
          X-Restart-Triggers = [ nirimapConfigFile ];
        };
        Install.WantedBy = [ config.variables.graphical.target ];
        Service = {
          Type = "simple";
          Restart = "on-failure";
          ExecStart = "${pkgs.nirimap}/bin/nirimap";
        };
      };
      systemd.user.services.niri-switcher = lib.mkIf (config.variables?niri-switcher && config.variables.niri-switcher) {
        Unit = {
          Description = "Niri-Switcher User Service";
          After = [ config.variables.graphical.target ];
        };
        Install.WantedBy = [ config.variables.graphical.target ];
        Service = {
          Type = "simple";
          Restart = "on-failure";
          ExecStart = "${pkgs.niri-switcher}/bin/niri-switcher";
          RuntimeDirectory = "niri-switcher";
        };
      };
      systemd.user.services.niri-pip = lib.mkIf (config.variables?niri-pip && config.variables.niri-pip) {
        Unit = {
          Description = "Niri Picture-in-Picture and sticky-window daemon";
          PartOf = [ config.variables.graphical.target ];
          After = [ config.variables.graphical.target ];
          Requisite = [ config.variables.graphical.target ];
          ConditionEnvironment = "NIRI_SOCKET";
          StartLimitIntervalSec = 0;
          X-Restart-Triggers = [ niriPipConfigFile ];
        };
        Install.WantedBy = [ config.variables.graphical.target ];
        Service = {
          Type = "simple";
          Restart = "always";
          RestartSec = "1s";
          TimeoutStopSec = "5s";
          KillMode = "control-group";
          NoNewPrivileges = true;
          UMask = "0077";
          ExecStart = "${pkgs.niri-pip}/bin/niripipd";
          ExecReload = "${pkgs.niri-pip}/bin/niripipd reload";
          RuntimeDirectory = "niri-pip";
        };
      };
      systemd.user.services.ws-first = {
        Unit = {
          Description = "WS first User Service";
          After = [ config.variables.graphical.target ];
        };
        Install.WantedBy = [ config.variables.graphical.target ];
        Service = {
          ExecStart = "${niriWorkspaceOrderSh "first" 1}";
          Restart = "always";
          RestartSec = 2;
          Type = "simple";
        };
      };
      systemd.user.services.ws-second = {
        Unit = {
          Description = "WS second User Service";
          After = [ config.variables.graphical.target ];
        };
        Install.WantedBy = [ config.variables.graphical.target ];
        Service = {
          ExecStart = "${niriWorkspaceOrderSh "second" 2}";
          Restart = "always";
          RestartSec = 2;
          Type = "simple";
        };
      };
    }
    {
      systemd.user.services = builtins.listToAttrs (
        map (o: {
          name = "wallpaper-${o.output}";
          value = {
            Unit = {
              Description = "Wallpaper for ${o.output} User Service";
              BindsTo = [ config.variables.graphical.target ];
              PartOf = [ config.variables.graphical.target ];
              After = [
                config.variables.graphical.target
                "noctalia.service"
              ];
              Requisite = [ config.variables.graphical.target ];
            };
            Install.WantedBy = [ config.variables.graphical.target ];
            Service = {
              Type = "oneshot";
              ExecStart = "${pkgs.noctalia}/bin/noctalia msg wallpaper-set ${o.output} ${o.wallpaper}";
            };
          };
        }) config.variables.outputs
      );
    }
  ];
}
