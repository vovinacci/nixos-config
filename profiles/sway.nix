# The sway desktop: compositor, tuigreet login, the wlroots session components
# and the helper scripts its config binds. Combine with workstation.nix.
{
  imports = [
    ../modules/system/greeter-tui.nix
    ../modules/system/desktop-wlroots.nix
    ../modules/system/desktop-sway.nix
    ../modules/system/sway-scripts.nix
  ];

  # Per-application remaps in sway need xremap's wlroots backend.
  services.xremap.withWlroots = true;
}
