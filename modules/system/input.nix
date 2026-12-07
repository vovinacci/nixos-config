{ ... }: {
  # Logitech mouse/keyboard management: solaar, plus the udev rules and
  # ltunify that programs.solaar pulls in through hardware.logitech.wireless.
  # The user service runs solaar in the background (tray icon) so device
  # settings and rules apply after login; the sway session runs no XDG
  # autostart of its own.
  programs.solaar = {
    enable = true;
    userService.enable = true;
  };
}
