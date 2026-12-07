# Laptop hardware: battery and power management. The desktop comes from
# plasma.nix. Combine with workstation.nix.
{
  imports = [
    ../modules/system/power.nix
  ];
}
