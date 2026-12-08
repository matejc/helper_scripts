{
  pkgs,
  config,
  defaultUser,
  ...
}:
let
  variables = config.variables;
  nixos-wallpaper = pkgs.fetchurl {
    name = "nix-wallpaper.png";
    url = "https://raw.githubusercontent.com/NixOS/nixos-artwork/master/wallpapers/nix-wallpaper-nineish-solarized-dark.png";
    hash = "sha256-ZBrk9izKvsY4Hzsr7YovocCbkRVgUN9i/y1B5IzOOKo=";
  };
in
{
  imports = [
    ../../home/variables.nix
    ../../home/misc.nix
    ../../home/misc-gui.nix
    ../../home/dotfiles.nix
    ../../home/nixmy.nix
    ../../home/nix-index-database.nix
    ../../home/niri.nix
    ../../home/wireplumber
  ];

  config = {
    dotfiles.paths = [
      ../../dotfiles/gitconfig.nix
      ../../dotfiles/gitignore.nix
      ../../dotfiles/noctalialockscreen.nix
      ../../dotfiles/dd.nix
      ../../dotfiles/sync.nix
      ../../dotfiles/mypassgen.nix
      ../../dotfiles/countdown.nix
      ../../dotfiles/zed.nix
      ../../dotfiles/work.nix
      ../../dotfiles/jwt.nix
      ../../dotfiles/helix.nix
      ../../dotfiles/kitty.nix
      ../../dotfiles/tmux.nix
      ../../dotfiles/batstatus.nix
      ../../dotfiles/gravatar.nix
      ../../dotfiles/ghostty.nix
    ];
    variables = {
      homeDir = "/home/${variables.user}";
      user = defaultUser;
      profileDir = "${variables.homeDir}/.nix-profile";
      prefix = "${variables.homeDir}/workarea/helper_scripts";
      nixpkgs = "${variables.homeDir}/workarea/nixpkgs";
      binDir = "${variables.profileDir}/bin";
      lockscreen = "${variables.profileDir}/bin/lockscreen";
      wallpaper = "${nixos-wallpaper}";
      temperatures = [
        {
          device = "k10temp-pci-00c3";
          group = "Tctl";
          field_prefix = "temp1";
        }
      ];
      temperatureFiles = [ ];
      batteries = [ "1" ];
      fullName = "Matej Cotman";
      email = "matej.cotman@kumorion.com";
      gravatar = {
        id = "4da2b4fbe517560a41393bc38a9f2b40a05226ff1adf0840a6a0b841b20fc32f";
        hash = "sha256-bUa7RrA6M+NUqX7OZJ2khUoBrU0iGEzIZSflK4fPKOg=";
      };
      signing = {
        keyName = "id_ed25519";
        allowedSigners = [ "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAAR7U4sifmU9GVQCnY733DrTeEyatb91Munzgsrrfgg" ];
      };
      locale.all = "en_GB.UTF-8";
      wirelessInterfaces = [ "wlp192s0" ];
      ethernetInterfaces = [ ];
      mounts = [ "/" ];
      font_mono = {
        family = "SauceCodePro Nerd Font Mono";
        style = "Regular";
        size = 12.0;
        package = pkgs.nerd-fonts.sauce-code-pro;
      };
      font_propo = {
        family = "SauceCodePro Nerd Font Propo";
        style = "Regular";
        size = 13.0;
        package = pkgs.nerd-fonts.sauce-code-pro;
      };
      i3-msg = "${variables.graphical.exec} msg";
      term = null;
      programs = {
        filemanager = "${pkgs.pcmanfm}/bin/pcmanfm";
        terminal = "${config.programs.ghostty.package}/bin/ghostty";
        browser = "${variables.profileDir}/bin/firefox";
        editor = "${pkgs.helix}/bin/hx";
        launcher = "${pkgs.wofi}/bin/wofi --show run";
      };
      shell = "${variables.profileDir}/bin/zsh";
      shellRc = "${variables.homeDir}/.zshrc";
      sway.enable = false;
      graphical = rec {
        name = "niri";
        sessionName = "Niri";
        logout = "${exec} msg action quit --skip-confirmation";
        target = "graphical-session.target";
        waybar.prefix = "niri";
        exec = "${config.programs.niri.package}/bin/niri";
      };
      nirimap = true;
      niri-switcher = false;
      niri-sidebar = false;
      niri-pip = false;
      vims = {
        #q = "${pkgs.neovim-qt}/bin/nvim-qt --maximized --nvim ${variables.profileDir}/bin/nvim";
        # neo = ''${pkgs.neovide}/bin/neovide --neovim-bin "${variables.profileDir}/bin/nvim" --frame none'';
      };
      outputs = [
        {
          criteria = "eDP-1";
          position = "0,0";
          output = "eDP-1";
          mode = "2256x1504";
          scale = 1.2;
          workspaces = [ ];
          wallpaper = variables.wallpaper;
          status = "enable";
        }
        {
          criteria = "DP-3";
          position = "2256,0";
          output = "DP-3";
          mode = "2560x1440";
          scale = 1.0;
          workspaces = [ ];
          wallpaper = variables.wallpaper;
          status = "enable";
        }
      ];
      nixmy = {
        backup = "git@github.com:matejc/configurations.git";
        remote = "https://github.com/matejc/nixpkgs";
        nixpkgs = "${variables.nixpkgs}";
      };
      startup = [
        "${variables.profileDir}/bin/logseq-og"
        "${variables.profileDir}/bin/slack"
        "${variables.profileDir}/bin/browser"
      ];
      services = [
        {
          name = "kdeconnect-indicator";
          delay = 5;
          group = "always";
        }
      ];
    };
    home.stateVersion = "25.05";
    services.kanshi.enable = true;
    services.kdeconnect.enable = true;
    services.kdeconnect.indicator = true;
    # services.network-manager-applet.enable = true;
    home.packages = with pkgs; [
      slack
      teams-for-linux
      logseq-og
      pulseaudio
      networkmanagerapplet
      git-crypt
      jq
      yq-go
      proxychains-ng
      cproxy
      graftcp
      file-roller
      eog
      kubectl
      ttyd
      unzip
      stdenv.cc
      gnumake
      # python312Packages.python
      devenv
      tmux
      kitty
      quickemu
      spice-gtk
      sshfs
      docker
      podman-compose
      docker-compose
      remmina
      xauth
      sofka
      isolated_agent
      socat
    ];
    programs.direnv = {
      enable = true;
      enableZshIntegration = true;
    };
    programs.chromium.enable = true;
    programs.firefox.enable = true;
    # programs.zsh.initContent = ''
    #   . "${pkgs.asdf-vm}/share/asdf-vm/asdf.sh"
    #   autoload -Uz bashcompinit && bashcompinit
    #   . "${pkgs.asdf-vm}/share/asdf-vm/completions/asdf.bash"
    # '';
    home.sessionVariables = {
      SSH_ASKPASS = "${pkgs.seahorse}/libexec/seahorse/ssh-askpass";
    };
    programs.ghostty.enable = true;

    programs.wireplumber = {
      enable = false;
      autoconnect.rules = [{
        match = [ { application = "Firefox"; } { application = "/Chromium.*/"; } ];
        sinks = [
          "alsa_output.usb-Harman_International_Inc_JBL_Quantum_TWS_0000000000000000-00.analog-stereo"
          "alsa_output.usb-0b0e_Jabra_Speak_710_50C275E0324E-00.analog-stereo"
          "alsa_output.pci-0000_c1_00.6.analog-stereo"
        ];
        sources = [
          "alsa_input.usb-Harman_International_Inc_JBL_Quantum_TWS_0000000000000000-00.mono-fallback"
          "alsa_input.usb-0b0e_Jabra_Speak_710_08C8C2390BC2-00.mono-fallback"
          "alsa_input.pci-0000_c1_00.6.analog-stereo"
        ];
      }];
    };
  };
}
