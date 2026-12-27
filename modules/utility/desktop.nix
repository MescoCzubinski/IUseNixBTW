{ pkgs, lib, ... }:

let
  yaziCd = pkgs.writeShellScriptBin "yazicd" ''
    tmp="$(mktemp -t yazi-cwd.XXXXXX)"
    ${pkgs.yazi}/bin/yazi "$@" --cwd-file="$tmp"
    cwd="$(cat -- "$tmp")"
    rm -f -- "$tmp"
    [ -n "$cwd" ] && cd -- "$cwd"
    exec ${pkgs.bashInteractive}/bin/bash -i
  '';

  glowDesktop = pkgs.makeDesktopItem {
    name = "glow";
    desktopName = "Glow";
    exec = "kitty glow --tui %f";
    mimeTypes = [ "text/markdown" ];
  };
in

{
  # hyprland
  programs.hyprland.enable = true;
  security.pam.services.hyprlock = {};

  programs.kdeconnect.enable = true;

  xdg.portal = {
    enable = true;
    extraPortals = [
      pkgs.xdg-desktop-portal-hyprland
      pkgs.xdg-desktop-portal-gtk
      pkgs.xdg-desktop-portal-termfilechooser
    ];
    config.hyprland = {
      default = [ "hyprland" "gtk" ];
      "org.freedesktop.impl.portal.FileChooser" = [ "termfilechooser" ];
    };
  };

  xdg.mime.defaultApplications."text/markdown" = "glow.desktop";

  # fonts
  fonts.packages = with pkgs; [
    fira-code
    inter
    nerd-fonts.fira-code
    font-awesome
  ];
  fonts.fontconfig = {
    defaultFonts = {
      monospace = [ "FiraCode Nerd Font" ];
      sansSerif = [ "Inter" ];
      serif     = [ "Inter" ];
    };
  };

  # theme
  programs.dconf.profiles.user.databases = [
    {
      settings."org/gnome/desktop/interface" = {
        cursor-theme = "Bibata-Modern-Ice";
        cursor-size = lib.gvariant.mkInt32 24;
        gtk-theme = "Adwaita-dark";
        color-scheme = "prefer-dark";
      };
    }
  ];

  # dark theme for Qt apps (VLC, KDE Connect)
  qt = {
    enable = true;
    platformTheme = "gnome";
    style = "adwaita-dark";
  };

  environment.systemPackages = with pkgs; [
    # main
    hypridle
    hyprpaper
    hyprlock
    waybar

    vicinae # application launcher
    kitty # terminal
    eza # ls replacement
    chafa # terminal graphics
    yazi # file manager
    yaziCd
    btop # monitor of resources
    bat # cat replacement
    glow # markdown viewer
    glowDesktop
    fd # find replacement


    # management
    bluetui
    brightnessctl
    playerctl
    mako
    libnotify
    pwvucontrol

    # screenshots
    hyprshot
    wl-clipboard

    # theme & style
    fastfetch
    cmatrix

    wtype
    jq
  ];
}
