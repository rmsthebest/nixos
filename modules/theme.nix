# The one place to change how everything looks.
# Stylix applies this scheme and these fonts to Alacritty, Helix, waybar,
# sway, swaylock, mako, fuzzel, GTK and Qt (and exposes the colours for anything else).
{ pkgs, ... }:

{
  stylix = {
    enable = true;
    enableReleaseChecks = false; #we use unstable nixos
    polarity = "dark";

    # Any scheme from the base16-schemes package works, e.g. gruvbox-dark-medium,
    # nord, tokyo-night-dark, rose-pine ...
    base16Scheme = "${pkgs.base16-schemes}/share/themes/catppuccin-mocha.yaml";

    # Optional: also sets the sway wallpaper (and can generate a scheme from it)
    # image = ./wallpaper.png;

    fonts = {
      monospace = {
        package = pkgs.nerd-fonts.intone-mono; # Intel One Mono, Nerd Font build
        name = "IntoneMono Nerd Font";
      };
      sansSerif = {
        package = pkgs.noto-fonts;
        name = "Noto Sans";
      };
      serif = {
        package = pkgs.noto-fonts;
        name = "Noto Serif";
      };
      sizes = {
        terminal = 11;
        applications = 11;
        desktop = 11;
        popups = 11;
      };
    };
    cursor = {
    package = pkgs.capitaine-cursors;
      name = "capitaine-cursors";
      size = 24;
    };

    icons = {
      enable = true;
      package = pkgs.kora-icon-theme;
      dark = "kora";
      light = "kora-light";
    };
  };
}
