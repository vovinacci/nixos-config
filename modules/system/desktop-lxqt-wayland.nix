{ pkgs, utils, ... }:
# LXQt 2.x as a Wayland session on labwc (session name "lxqt-wayland"),
# offered at the login screen next to Plasma.
#
# Workaround: nixos-26.05's services.xserver.desktopManager.lxqt registers
# only the X11 session; the Wayland session exists solely as the package
# lxqt.lxqt-wayland-session, which no NixOS module wires up. This module
# installs what that X11 module installs, minus its X11 session and its
# pinentry default (gpg-agent's pinentry is set in shell.nix), and registers
# the Wayland session. Remove it once the lxqt module offers the Wayland
# session itself - check the module source on each nixpkgs update.
#
# The compositor LXQt starts is chosen in ~/.config/lxqt/session.conf
# (dotfiles); labwc comes from desktop-labwc.nix.
{
  # Minus the X11 session's window manager (openbox, obconf-qt) and screen
  # saver (xscreensaver): here labwc manages windows and swaylock locks.
  environment.systemPackages =
    utils.removePackagesByName
      (pkgs.lxqt.preRequisitePackages ++ pkgs.lxqt.corePackages ++ pkgs.lxqt.optionalPackages)
      [ pkgs.openbox pkgs.lxqt.obconf-qt pkgs.xscreensaver ]
    # The X11 module also installs its icon theme, breeze-icons; here
    # desktop-plasma.nix already does.
    ++ [ pkgs.lxqt.lxqt-wayland-session ];

  services.displayManager.sessionPackages = [ pkgs.lxqt.lxqt-wayland-session ];

  # LXQt installs its default configuration under share/lxqt, which the
  # session manager finds through the linked /share directory.
  environment.pathsToLink = [ "/share" ];

  # Virtual file systems for PCManFM-Qt.
  services.gvfs.enable = true;

  xdg.portal.lxqt.enable = true;
}
