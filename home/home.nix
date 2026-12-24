{ pkgs, lib, config, inputs, stateVersion, ... }:

let
  lock = "${pkgs.swaylock}/bin/swaylock -f";
  swaymsg = "${pkgs.sway}/bin/swaymsg";
  colors = config.lib.stylix.colors.withHashtag;

  # Which file types open in which app (see xdg.mimeApps below)
  imageTypes = [
    "image/png" "image/jpeg" "image/gif" "image/webp"
    "image/bmp" "image/tiff" "image/avif" "image/svg+xml"
  ];
  videoTypes = [
    "video/mp4" "video/x-matroska" "video/webm" "video/quicktime"
    "video/x-msvideo" "video/mpeg" "video/ogg"
  ];
  setAll = app: types: lib.genAttrs types (_: app);

  # Edit the app on either line to change what opens each group of files
  imageDefaults = setAll "imv-dir.desktop" imageTypes;
  videoDefaults = setAll "mpv.desktop" videoTypes;
in
{
  imports = [ inputs.spicetify-nix.homeManagerModules.default ];

  # Set once, then leave it alone.
  home.stateVersion = stateVersion;

  home.packages = with pkgs; [
    libnotify       # notify-send
    brightnessctl
    grim            # screenshots
    slurp           # region select for grim
    wl-clipboard
    playerctl       #media control
    nil
    bluetui
  ];

  programs.ripgrep.enable = true;
  programs.btop.enable = true;
  # programs.jq.enable = true;
  programs.fzf.enable = true;
  # programs.gh.enable = true;

  programs.git = {
    enable = true;
    settings.user = {
      name = "tony";
      email = "tony@potato.eco";
    };
  };

  # Browser. Bookmarks, history, passwords and (by default) add-ons come from
  # Firefox Sync once you sign in, so nothing about those is declared here.
  programs.firefox = {
    enable = true;
    profiles.default = {
      id = 0;
      name = "default";
      isDefault = true;
    };
  };
  # Stylix only themes the profiles you name here
  stylix.targets.firefox.profileNames = [ "default" ];

  programs.fish.enable = true;

  # Your SSH config, kept as written. Private keys are NOT part of this repo:
  # only the paths to them appear here, and the key files live in ~/.ssh.
  home.file.".ssh/config".text = ''
    AddKeysToAgent yes

    Host imsevimse
      Hostname 103.177.248.199
      User cameron
      Port 60123
      IdentityFile ~/.ssh/netcup

    Match host github.com
      IdentityFile ~/.ssh/id_ed25519_github

    Host forge.potato.eco
      IdentityFile ~/.ssh/id_ed25519_github
  '';

  # Media viewers
  programs.imv.enable = true;
  programs.mpv.enable = true;

  xdg.portal = {
    enable = true;
    wlr.enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
    config.sway.default = [ "wlr" "gtk" ];
  };
  xdg.userDirs = {
    enable = true;
    createDirectories = true;
  };
  # Default apps. imv-dir opens the clicked image and lets you step through the
  # rest of its folder; use "imv.desktop" instead to open just the one file.
  xdg.mimeApps = {
    enable = true;
    defaultApplications = imageDefaults // videoDefaults;
  };

  services.network-manager-applet.enable = true
  # services.gnome.gnome-keyring.enable = true;
  # security.pam.services.greetd.enableGnomeKeyring = true;

  # Colours and fonts for all of these come from modules/theme.nix (Stylix)
  programs.alacritty.enable = true;
  programs.helix.enable = true;
  programs.fuzzel.enable = true;
  programs.swaylock.enable = true;
  services.mako.enable = true;

  # Idle handling: lock after 5 min, screen off after 5.5 min, lock before suspend
  services.swayidle = {
    enable = true;
    timeouts = [
      {
        timeout = 300;
        command = lock;
      }
      {
        timeout = 330;
        command = "${swaymsg} 'output * power off'";
        resumeCommand = "${swaymsg} 'output * power on'";
      }
    ];
    events = [
      {
        event = "before-sleep";
        command = lock;
      }
    ];
  };

  # Status bar (Stylix sets the base colours and font; this is layout only)
  programs.waybar = {
    enable = true;
    systemd.enable = true;
    settings.mainBar = {
      layer = "top";
      position = "top";
      height = 28;
      modules-left = [ "sway/workspaces" "sway/mode" ];
      modules-center = [ "clock" ];
      modules-right = [ "pulseaudio" "network" "bluetooth" "battery" "tray" ];

      clock.format = "{:%a %d %b  %H:%M}";
      battery = {
        format = "BAT {capacity}%";
        format-charging = "CHG {capacity}%";
      };
      network = {
        format-wifi = "{essid} {signalStrength}%";
        format-ethernet = "{ipaddr}";
        format-disconnected = "offline";
      };
      pulseaudio = {
        format = "VOL {volume}%";
        format-muted = "muted";
      };
      bluetooth = {
        format = "BT {status}";
        format-connected = "BT {device_alias}";
        tooltip-format-connected = "{num_connections} connected";
        on-click = "alacritty -e bluetui";
      };
      network.on-click = "alacritty -e nmtui";
      tray = {
        spacing = 10;
        icon-size = 18;
      };
    };
    style = ''
      #workspaces button {
        padding: 0 8px;
      }
      #workspaces button.focused {
        background: ${colors.base02};
      }
      #clock, #battery, #network, "bluetooth", #pulseaudio, #tray {
        padding: 0 10px;
      }
    '';
  };

  # services.mpris-proxy.enable = true; # enable if spotify buttons dont work
  # Spotify + Spicetify (don't also install pkgs.spotify; this installs it).
  # Colours come from modules/theme.nix through Stylix's spicetify target,
  # so there is deliberately no `theme` or `colorScheme` here.
  programs.spicetify =
    let
      spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system};
    in
    {
      enable = true;
      enabledCustomApps = with spicePkgs.apps; [
        marketplace
      ];
      enabledExtensions = with spicePkgs.extensions; [
        shuffle
        adblock
      ];
    };

  wayland.windowManager.sway = {
    enable = true;
    package = null; # sway itself is installed by NixOS (programs.sway)
    config = {
      modifier = "Mod4";
      terminal = "alacritty";
      menu = "fuzzel";
      bars = [ ]; # waybar replaces swaybar

      # Thunar in daemon mode handles automounting of USB sticks and such
      startup = [
        { command = "thunar --daemon"; }
      ];

      input."type:keyboard".xkb_layout = "se";

      input."type:touchpad" = {
        tap = "enabled";
        natural_scroll = "enabled";
      };
      window.titlebar = false;
      floating.titlebar = false;

      keybindings = lib.mkOptionDefault {
        "Mod4+Escape" = "exec ${lock}";
        "XF86MonBrightnessUp" = "exec brightnessctl set 5%+";
        "XF86MonBrightnessDown" = "exec brightnessctl set 5%-";
        "XF86AudioRaiseVolume" = "exec wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+";
        "XF86AudioLowerVolume" = "exec wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-";
        "XF86AudioMute" = "exec wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
        "XF86AudioMicMute" = "exec wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"; 
        "XF86AudioPlay" = "exec playerctl play-pause";
        "XF86AudioNext" = "exec playerctl next";
        "XF86AudioPrev" = "exec playerctl previous";
        "Print" = ''exec grim -g "$(slurp)" - | wl-copy'';
      };
    };
    extraConfig = "include /etc/sway/config.d/*";
  };
}
