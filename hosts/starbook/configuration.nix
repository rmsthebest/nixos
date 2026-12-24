{ pkgs, lib, stateVersion, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/theme.nix
  ];

  # Flakes + new CLI
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
  };
  nix.optimise.automatic = true;

  # Boot
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.systemd-boot.configurationLimit = 5

  # Graphical boot splash. It also shows the disk-unlock prompt.
  # (The LUKS device and filesystems themselves live in hardware-configuration.nix,
  # which nixos-generate-config creates during install.)
  boot.plymouth.enable = true;
  boot.initrd.kernelModules = [ "amdgpu" ]; # load the GPU driver early so the splash is full resolution
  boot.consoleLogLevel = 0;
  boot.kernelParams = [ "quiet" "splash" "udev.log_level=3" ];
  boot.initrd.systemd.services.raise-backlight = {
  description = "Raise panel brightness for the disk unlock prompt";
  wantedBy = [ "initrd.target" ];
  after = [ "systemd-modules-load.service" ];
  serviceConfig.Type = "oneshot";
  script = ''
    # wait up to 5s for the amdgpu backlight device to appear
    for i in $(seq 50); do
      for b in /sys/class/backlight/*; do
        [ -e "$b/max_brightness" ] || continue
        echo $(( $(cat "$b/max_brightness") * 70 / 100 )) > "$b/brightness"
        exit 0
      done
      sleep 0.1
    done
  '';
};

  # Swedish keyboard on the console, including the disk-unlock prompt
  console.keyMap = "sv-latin1";
  console.earlySetup = true;

  # Compressed swap in RAM, no swap partition needed
  zramSwap.enable = true;

  # Networking and locale (change these)
  networking.hostName = "starbook";
  networking.networkmanager.enable = true;
  time.timeZone = "Europe/Stockholm";
  i18n.defaultLocale = "en_GB.UTF-8";

  # User (change tony, and change the password after first login with `passwd`)
  users.users.tony = {
    isNormalUser = true;
    shell = pkgs.fish;
    extraGroups = [ "wheel" "networkmanager" "video" ];
    initialPassword = "changeme";
  };

  # Sway (installed system-wide; its config lives in Home Manager)
  programs.sway = {
    enable = true;
    wrapperFeatures.gtk = true;
  };

  # Lets swaylock verify your password
  security.pam.services.swaylock = { };
  services.fwupd.enable = true;

  # Simple console login screen that launches sway
  services.greetd = {
    enable = true;
    settings.default_session = {
      command = "${pkgs.tuigreet}/bin/tuigreet --time --cmd sway";
      user = "greeter";
    };
  };

  # File manager: Thunar with archive and removable-media plugins
  programs.thunar = {
    enable = true;
    plugins = with pkgs; [ thunar-archive-plugin thunar-volman ];
  };
  programs.xfconf.enable = true;      # lets Thunar save its settings outside Xfce
  services.gvfs.enable = true;        # mounting USB sticks, trash, MTP phones, network shares
  services.udisks2.enable = true;     # backend that does the actual mounting
  services.tumbler.enable = true;     # thumbnails

  # fish as the login shell. It has to be enabled system-wide too, so NixOS
  # lists it as a valid shell and loads the system environment into it.
  programs.fish.enable = true;

  # ssh-agent as a systemd user service. The socket is $XDG_RUNTIME_DIR/ssh-agent
  # and SSH_AUTH_SOCK points at it in shells that load the NixOS environment.
  programs.ssh.startAgent = true;

  # Audio, bluetooth, power
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };
  hardware.bluetooth.enable = true;
  services.power-profiles-daemon.enable = true;

  # AMD firmware blobs (wifi, GPU, etc.)
  hardware.enableRedistributableFirmware = true;

  # Fonts are configured in modules/theme.nix (Stylix installs them)

  # Settings storage that GTK apps expect under sway
  programs.dconf.enable = true;

  # Spotify is unfree; allow only that one
  nixpkgs.config.allowUnfreePredicate = pkg:
    builtins.elem (lib.getName pkg) [ "spotify" ];

  # Default editor (Helix itself is installed in home/home.nix).
  # Set here so it applies to every terminal, sudoedit, git, etc.
  environment.sessionVariables = {
    EDITOR = "hx";
    VISUAL = "hx";
  };

  # Keep this list tiny; everything personal goes in home/home.nix
  environment.systemPackages = with pkgs; [
    git
    vim
    curl
    ffmpegthumbnailer # video thumbnails (tumbler uses it if installed)
    file-roller
  ];

  security.polkit.enable = true;

systemd.user.services.polkit-gnome-authentication-agent-1 = {
  description = "polkit-gnome-authentication-agent-1";
  wantedBy = [ "graphical-session.target" ];
  wants = [ "graphical-session.target" ];
  after = [ "graphical-session.target" ];
  serviceConfig = {
    Type = "simple";
    ExecStart = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
    Restart = "on-failure";
    RestartSec = 1;
    TimeoutStopSec = 10;
  };
};

  # Defined once in flake.nix. Never change it.
  system.stateVersion = stateVersion;
}
