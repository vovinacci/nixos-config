{ lib, ... }:
# KDE Plasma 6 on Wayland, logged in through SDDM. The plasma6 module already
# enables power-profiles-daemon, upower (with powerManagement), fwupd, the KDE
# portal and KWallet's PAM integration, and makes "plasma" the default
# session; none of that is repeated here. Plasma's own settings (shortcuts,
# KRunner, window rules, Baloo indexing) live in the user's dotfiles.
#
# One Secret Service for every session: gnome-keyring (desktop-common.nix),
# so Electron apps find the same secrets in Plasma and in labwc. KWallet's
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
  services.orca.enable = false;

  # plasma6 hooks DrKonqi into every core dump on the system. Outside a Plasma
  # session (labwc, LXQt) its per-user launcher aborts, and each abort is a
  # new core dump that starts another launcher - seen as a loop of failed
  # drkonqi-coredump-launcher units in the VM. Crashes stay in coredumpctl.
  systemd.services."drkonqi-coredump-processor@".wantedBy = lib.mkForce [ ];

  services.displayManager.sddm = {
    enable = true;
    # SDDM's greeter runs as a Wayland client of kwin instead of on an X server,
    # so no X server is installed for the login screen alone.
    wayland.enable = true;
  };
}
