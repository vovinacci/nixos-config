{ config, pkgs, lib, ... }:
# Graphical-system parts every desktop session shares, whatever the
# compositor: fonts, the Secret Service, disk mounting, accessibility, the
# browser, terminal and GTK theme. Session-specific parts live in
# desktop-sway.nix, desktop-wlroots.nix and the laptop session modules.
{
  hardware.i2c.enable = true;  # DDC/CI brightness control via ddcutil

  xdg.portal.enable = true;

  # Secret Service for Electron apps (Slack, VSCode) and libsecret. Unlocked at
  # login through the display manager's PAM stack, which includes `login`.
  services.gnome.gnome-keyring.enable = true;
  # gcr-ssh-agent defaults to on with gnome-keyring. gpg-agent is the SSH agent
  # here (YubiKey), and only one can own SSH_AUTH_SOCK.
  services.gnome.gcr-ssh-agent.enable = false;

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    nerd-fonts.fira-mono
    nerd-fonts.iosevka
    nerd-fonts.meslo-lg
    commit-mono
    noto-fonts
    noto-fonts-color-emoji
  ];

  # mkBefore: desktop environment modules (plasma6: Hack, Noto) define these
  # lists too, and list definitions are concatenated, so without it their
  # fonts would come first and win.
  fonts.fontconfig.defaultFonts = {
    sansSerif = lib.mkBefore [ "Noto Sans" ];
    serif      = lib.mkBefore [ "Noto Serif" ];
    monospace  = lib.mkBefore [ "JetBrainsMono Nerd Font" ];
    emoji      = lib.mkBefore [ "Noto Color Emoji" ];
  };

  services.udisks2.enable = true;

  # Let wheel users mount/unmount/eject internal (non-removable) disks via
  # udisks2 without an admin password. yazi's mount manager (=v) calls
  # `udisksctl --no-user-interaction`, which cannot show a polkit prompt; on a
  # single-user physical workstation, granting wheel directly is the pragmatic
  # way to make =v work for fixed disks such as the Windows NTFS volume.
  security.polkit.extraConfig = ''
    polkit.addRule(function(action, subject) {
      if (subject.isInGroup("wheel") && (
            action.id == "org.freedesktop.udisks2.filesystem-mount" ||
            action.id == "org.freedesktop.udisks2.filesystem-mount-system" ||
            action.id == "org.freedesktop.udisks2.filesystem-unmount-others" ||
            action.id == "org.freedesktop.udisks2.eject-media" ||
            action.id == "org.freedesktop.udisks2.power-off-drive")) {
        return polkit.Result.YES;
      }
    });
  '';

  # Accessibility bus for GTK apps; without it they log "Couldn't connect to
  # accessibility bus" and pause at startup waiting for it.
  services.gnome.at-spi2-core.enable = true;

  programs.firefox = {
    enable = true;
    # Alt alone does not show the menu bar (F10 still does): Alt is the Cmd
    # key here (xremap, keymap.nix), so tapping or releasing it is common.
    preferences."ui.key.menuAccessKeyFocuses" = false;
    # Firefox's own manager keeps ordinary logins; the password vault keeps
    # the critical ones. Locked (preferencesStatus defaults to "locked"),
    # because the Bitwarden extension otherwise takes this setting over and
    # switches saving off through the privacy API.
    preferences."signon.rememberSignons" = true;
    # Bitwarden in every profile; each profile logs in to its own vault, or
    # to none.
    policies.ExtensionSettings."{446900e4-71c2-419f-a6a7-df9c091e268b}" = {
      installation_mode = "force_installed";
      install_url = "https://addons.mozilla.org/firefox/downloads/latest/bitwarden-password-manager/latest.xpi";
    };
  };

  environment.systemPackages = with pkgs; [
    ghostty
    # wl-copy/wl-paste for every session: yazi's wl-clipboard plugin and the
    # sway bindings use them.
    wl-clipboard
    ddcutil

    # GTK theme, icons and cursor; selected by the user's GTK settings.
    # Community Catppuccin theme (Fausto-Korpsvart); the official catppuccin/gtk
    # port was archived upstream in June 2024.
    (magnetic-catppuccin-gtk.override {
      accent = [ "blue" ];
      shade  = "dark";
    })
    # Papirus with Catppuccin Mocha blue folders; it contains the whole Papirus
    # theme (Papirus-Dark included), so papirus-icon-theme is not listed.
    (catppuccin-papirus-folders.override {
      flavor = "mocha";
      accent = "blue";
    })
    catppuccin-cursors.mochaDark
  ];

  # Session-neutral only. Variables that suit one session and break another
  # (QT_QPA_PLATFORMTHEME, the Java reparenting flag) belong to that session:
  # desktop-sway.nix, or the compositor's environment file in the dotfiles.
  environment.sessionVariables = {
    NIXOS_OZONE_WL  = "1";
    QT_QPA_PLATFORM = "wayland;xcb";
  };
}
