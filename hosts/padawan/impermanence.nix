{ config, ... }: {
  environment.persistence."/persist" = {
    hideMounts = true;
    directories = [
      "/etc/nixos"
      "/etc/NetworkManager/system-connections"
      "/var/lib/NetworkManager"
      "/var/lib/docker"
      "/var/lib/nixos"
      "/var/lib/bluetooth"
      # Print queues added with lpadmin or in System Settings.
      "/var/lib/cups"
      # fwupd metadata cache; without it every boot re-downloads the LVFS index.
      "/var/lib/fwupd"
      # Last selected power profile, restored at boot.
      "/var/lib/power-profiles-daemon"
      # Battery charge history behind the panel's battery graphs.
      "/var/lib/upower"
      # tuigreet's last user and session, so the login screen preselects them.
      # Written by the greeter, which runs as user greeter.
      { directory = "/var/cache/tuigreet"; user = "greeter"; group = "greeter"; mode = "0755"; }
      # Enrolled fingerprints (fprintd); without it every reboot loses them.
      { directory = "/var/lib/fprint"; mode = "0700"; }
      # Secure Boot keys (sbctl): lanzaboote signs every generation with them.
      # Lost, no new generation boots until the firmware is reset to Setup Mode
      # and fresh keys are enrolled.
      { directory = "/var/lib/sbctl"; mode = "0700"; }
      # Account pictures shown by Plasma (accounts-daemon, enabled by plasma6).
      "/var/lib/AccountsService"
      # Screen brightness, restored at boot by systemd-backlight.
      "/var/lib/systemd/backlight"
      # Wi-Fi and Bluetooth soft-block state, restored at boot by systemd-rfkill.
      "/var/lib/systemd/rfkill"
      # systemd timer stamps. Without these, Persistent= timers (nh-clean,
      # fwupd-refresh, fstrim) reset their "last run" on every boot and a
      # weekly timer on a machine rebooted more often than weekly never fires.
      "/var/lib/systemd/timers"
      # Kernel logs rescued from EFI pstore after a crash. systemd-pstore moves
      # them out of NVRAM on the next boot; on tmpfs that copy would be the only
      # one, and the following reboot would lose it.
      "/var/lib/systemd/pstore"
      "/var/lib/systemd/coredump"
      "/var/log"
    ];
    files = [
      "/etc/machine-id"
      "/etc/ssh/ssh_host_ed25519_key"
      "/etc/ssh/ssh_host_ed25519_key.pub"
    ];
  };
}
