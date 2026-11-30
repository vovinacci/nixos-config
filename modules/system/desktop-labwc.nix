{ pkgs, ... }:
# labwc: a stacking, keyboard-driven wlroots compositor in the Openbox
# tradition, offered at the login screen next to Plasma. Its rc.xml, menu,
# autostart and environment file live in the user's dotfiles; the panel,
# launcher and notifications come from desktop-wlroots.nix.
{
  # Installs labwc and registers its session with the display manager. Through
  # nixpkgs' wayland-session.nix it also enables the wlr and gtk portals,
  # swaylock's PAM service, polkit and XWayland, as programs.sway does.
  programs.labwc.enable = true;

  # labwc sessions use xdg.portal.config.wlroots (wlr, then gtk); the gtk
  # portal does not implement Secret, so route it to gnome-keyring, as
  # desktop-sway.nix does for sway.
  xdg.portal.config.wlroots."org.freedesktop.impl.portal.Secret" = [ "gnome-keyring" ];

  # User services that need the compositor (xremap, solaar) start with
  # graphical-session.target, which labwc does not start by itself, unlike
  # Plasma, and unlike sway, for which programs.sway provides
  # sway-session.target. The labwc autostart in the dotfiles starts this target
  # after importing WAYLAND_DISPLAY into the systemd user manager:
  #   systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP
  #   systemctl --user start labwc-session.target
  # LXQt on labwc runs the same autostart.
  systemd.user.targets.labwc-session = {
    description = "labwc compositor session";
    documentation = [ "man:systemd.special(7)" ];
    bindsTo = [ "graphical-session.target" ];
    wants = [ "graphical-session-pre.target" ];
    after = [ "graphical-session-pre.target" ];
  };

  environment.systemPackages = with pkgs; [
    swaylock
    swayidle
    # Output profiles: switches layout and scale when an external monitor
    # is plugged in or removed.
    kanshi
    # Backlight keys; Plasma drives the backlight through powerdevil instead.
    brightnessctl
  ];
}
