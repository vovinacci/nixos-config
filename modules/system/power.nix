{ pkgs, ... }:
# Battery and power management for laptops, independent of the desktop
# session. Firmware updates (fwupd) are in common.nix.
{
  # CPU and platform power profiles through amd-pstate-epp / platform_profile.
  # Conflicts with TLP and auto-cpufreq, which must stay off.
  services.power-profiles-daemon.enable = true;

  # Battery state over D-Bus for the panel, and critical-level actions.
  services.upower.enable = true;

  # Charge the battery to 80% only, which slows its wear on a laptop that is
  # mostly plugged in. Set here, once, for every session; Plasma's own battery
  # charge limit setting must stay unset, or the two fight over the value.
  # The attribute appears only once thinkpad_acpi has hooked into the battery,
  # which udev coldplug loads in no fixed order relative to this unit, so it
  # waits up to 30 s for it. The embedded controller also keeps the value
  # across reboots.
  systemd.services.battery-charge-limit = {
    description = "Limit battery charge to 80%";
    wantedBy = [ "multi-user.target" ];
    serviceConfig.Type = "oneshot";
    script = ''
      attr=/sys/class/power_supply/BAT0/charge_control_end_threshold
      for _ in $(seq 30); do
        if [ -w "$attr" ]; then
          echo 80 > "$attr"
          exit 0
        fi
        sleep 1
      done
      echo "$attr did not appear" >&2
      exit 1
    '';
  };

  # Measuring tool: `sudo powertop` shows what keeps the CPU awake.
  environment.systemPackages = [ pkgs.powertop ];
}
