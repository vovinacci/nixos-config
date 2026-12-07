{ config, pkgs, ... }: {
  hardware.bluetooth = {
    enable = true;
    # Experimental exposes battery levels of connected devices over D-Bus.
    settings.General.Experimental = true;
  };
  # The Bluetooth UI belongs to the desktop: Plasma ships bluedevil; the
  # wlroots session gets blueman from desktop-wlroots.nix.
}
