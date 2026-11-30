{ ... }:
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
  services.desktopManager.plasma6.enable = true;

  services.displayManager.sddm = {
    enable = true;
    # SDDM's greeter runs as a Wayland client of kwin instead of on an X server,
    # so no X server is installed for the login screen alone.
    wayland.enable = true;
  };
}
