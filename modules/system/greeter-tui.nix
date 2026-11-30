{ config, pkgs, ... }:
# Text login through greetd and tuigreet, offering every installed Wayland
# session (Plasma, labwc, LXQt on labwc) from tuigreet's session menu (F3).
# darkhero has its own greetd setup in desktop-sway.nix, fixed to sway.
#
# Logging in here instead of through SDDM costs Plasma only SDDM's extras:
# user avatars and switching users from the lock screen. gnome-keyring still
# unlocks at login: the greetd module enables it on its PAM service.
let
  sessions = "${config.services.displayManager.sessionData.desktops}/share/wayland-sessions";
in
{
  services.greetd = {
    enable = true;
    # Gives tuigreet the TTY to itself, so kernel and service messages do not
    # draw over the greeter.
    useTextGreeter = true;
    # --remember and --remember-session preselect the last user and session;
    # tuigreet keeps them in /var/cache/tuigreet (persisted in the host's
    # impermanence.nix).
    settings.default_session.command = builtins.concatStringsSep " " [
      "${pkgs.tuigreet}/bin/tuigreet"
      "--time"
      "--asterisks"
      "--remember"
      "--remember-session"
      "--sessions ${sessions}"
    ];
  };
}
