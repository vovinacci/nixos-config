{ config, pkgs, lib, ... }: {
  # The sway session: the compositor (GTK wrapper on by default), PAM for
  # swaylock, polkit, XWayland, dconf, and the wlr + gtk portals. The sway
  # config itself lives in the user's dotfiles.
  programs.sway = {
    enable = true;
    # Replaces the upstream default (foot, wmenu, brightnessctl, ...), which
    # this session does not use; grim is in desktop-wlroots.nix.
    extraPackages = with pkgs; [ swaylock swayidle ];
  };

  # programs.sway already adds the wlr and gtk portals and sets
  # xdg.portal.config.sway: ScreenCast and Screenshot to wlr, everything else
  # to gtk, Inhibit disabled. Only Secret is added here, since the gtk portal
  # does not implement it.
  xdg.portal.config.sway."org.freedesktop.impl.portal.Secret" = [ "gnome-keyring" ];

  # Screencast lifecycle is otherwise invisible: Electron apps (Slack) can stop
  # sharing in their UI while the portal session stays open. exec_after fires
  # only once every screencast has really ended, so a missing "ended"
  # notification means the app leaked its session - `$mod+Shift+s` kills it.
  xdg.portal.wlr.settings.screencast = {
    exec_before = "${pkgs.libnotify}/bin/notify-send -a screencast 'Screen sharing started'";
    exec_after  = "${pkgs.libnotify}/bin/notify-send -a screencast 'Screen sharing ended'";
    # The output runs at 144 Hz; viewers gain nothing above 60.
    max_fps = 60;
  };

  services.greetd = {
    enable = true;
    # Gives tuigreet the TTY to itself, so kernel and service messages (the
    # host raises consoleLogLevel) do not draw over the greeter.
    useTextGreeter = true;
    settings.default_session.command =
      "${pkgs.tuigreet}/bin/tuigreet --time --cmd sway";
  };

  environment.systemPackages = with pkgs; [
    autotiling
    swayr
  ];

  environment.sessionVariables = {
    _JAVA_AWT_WM_NONREPARENTING = "1";
    QT_QPA_PLATFORMTHEME        = "gtk3";
  };
}
