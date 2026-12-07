# The Plasma desktop: Plasma 6 behind tuigreet, with xremap's KDE backend for
# per-application remaps. The main session on padawan; on darkhero the second
# session next to sway (tuigreet session menu, F3). Combine with
# workstation.nix.
{
  imports = [
    ../modules/system/greeter-tui.nix
    ../modules/system/desktop-plasma.nix
  ];

  services.xremap.withKDE = true;
}
