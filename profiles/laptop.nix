# The laptop desktop: Plasma 6 as the default session behind tuigreet, with labwc
# and LXQt on labwc as alternative sessions for comparison, plus battery and
# power management. Combine with workstation.nix.
{
  imports = [
    ../modules/system/power.nix
    ../modules/system/greeter-tui.nix
    ../modules/system/desktop-plasma.nix
    ../modules/system/desktop-wlroots.nix
    ../modules/system/desktop-labwc.nix
    ../modules/system/desktop-lxqt-wayland.nix
  ];

  # xremap picks the window-tracking backend at runtime (--desktop auto), so
  # per-application remaps work in Plasma (KDE) and in labwc (wlroots). With
  # two backends the flake builds xremap-full instead of a single-backend
  # package.
  services.xremap.withKDE = true;
}
