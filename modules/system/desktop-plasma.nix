{ lib, pkgs, ... }:
# KDE Plasma 6 on Wayland, logged in through tuigreet (greeter-tui.nix). The
# plasma6 module already enables power-profiles-daemon, upower (with
# powerManagement), fwupd, the KDE portal and KWallet's PAM integration; none
# of that is repeated here. Plasma's own settings (shortcuts,
# KRunner, window rules, Baloo indexing) live in the user's dotfiles.
#
# One Secret Service for every session: gnome-keyring (desktop-common.nix),
# so Electron apps find the same secrets in Plasma and in sway. KWallet's
# own Secret Service API must stay off, in the dotfiles' kwalletrc
# ([org.freedesktop.secrets] apiEnabled=false); otherwise whichever daemon
# claims org.freedesktop.secrets first wins.
{
  services.desktopManager.plasma6 = {
    enable = true;
    # The Qt5/KF5 compatibility layer (~150 MiB) only serves Qt5 applications,
    # and none is installed.
    enableQt5Integration = false;
  };

  # plasma6 turns these on by default. KDE PIM installs Akonadi, its search
  # indexer and a MariaDB server (~370 MiB) for KMail/Kontact, which are not
  # used. Orca is the screen reader; brltty comes with it.
  programs.kde-pim.enable = false;

  # Default applications not used here (~355 MiB). Only packages from the
  # plasma6 module's optional list can be excluded; others, such as
  # plasma-browser-integration, are ignored.
  environment.plasma6.excludePackages = with pkgs.kdePackages; [
    # Extra wallpapers (~217 MiB); the default one ships with plasma-workspace.
    plasma-workspace-wallpapers
    # The X11 session; only Wayland is offered.
    kwin-x11
    # Editor, music player and manuals; Neovim covers editing.
    kate
    elisa
    khelpcenter
    # PackageKit/Flatpak store; software comes from this flake.
    discover
    # RDP server for the desktop session; nothing should listen for it.
    krdp
    # Version-control and cloud overlays in Dolphin.
    dolphin-plugins
  ];
  services.orca.enable = false;

  # Plasma side of the sway look (THEME-kde-from-sway.md): Catppuccin Mocha,
  # blue accent. Global theme, colour scheme, Plasma style, window decoration
  # and splash; selected per user in System Settings or with
  # plasma-apply-lookandfeel. GTK theme, icons and cursor: desktop-common.nix.
  environment.systemPackages = [
    (pkgs.catppuccin-kde.override {
      flavour = [ "mocha" ];
      accents = [ "blue" ];
      winDecStyles = [ "modern" ];
    })
  ];

  # plasma6 hooks DrKonqi into every core dump on the system. Outside a Plasma
  # session (sway) its per-user launcher aborts, and each abort is a
  # new core dump that starts another launcher - seen as a loop of failed
  # drkonqi-coredump-launcher units in the VM. Crashes stay in coredumpctl.
  systemd.services."drkonqi-coredump-processor@".wantedBy = lib.mkForce [ ];
}
