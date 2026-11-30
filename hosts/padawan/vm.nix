{ lib, username, ... }:
# Overrides for `nixos-rebuild build-vm --flake .#padawan` only; the installed
# system never sees them. Lets the desktop sessions be tried on darkhero
# before the laptop exists. The VM has its own disk, no TPM, YubiKey, battery
# or host age key, and its root is not a tmpfs, so impermanence is not tested.
{
  virtualisation.vmVariant = {
    virtualisation = {
      memorySize = 8192;
      cores      = 4;
      # Plasma and kwin need OpenGL; virtio-gpu with virgl provides it, shown
      # in a GTK window on the host's Wayland session.
      qemu.options = [ "-device virtio-vga-gl" "-display gtk,gl=on" ];
    };

    # The VM boots from its own virtual disk; without these, the initrd would
    # wait for the padawan-crypt partition, which does not exist there.
    boot.initrd.luks.devices = lib.mkForce { };
    swapDevices = lib.mkForce [ ];

    # The VM cannot decrypt the sops password hash (no host age key), so both
    # accounts get a fixed password instead. sops-nix still logs its failure
    # at activation; that is expected here.
    users.users.${username} = {
      hashedPasswordFile = lib.mkForce null;
      initialPassword    = "vm";
    };
    users.users.root = {
      hashedPasswordFile = lib.mkForce null;
      initialPassword    = "vm";
    };

    # No battery in the VM; the unit would only fail.
    systemd.services.battery-charge-limit.enable = false;
  };
}
