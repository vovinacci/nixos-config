{ lib, username, ... }:
# Occasional test VMs: QEMU/KVM through libvirt, managed with virt-manager
# (GUI) or virsh. NixOS configurations themselves are tested with
# `nh os build-vm` and need none of this.
#
# Like docker, libvirtd is socket-activated: it starts when virt-manager or
# virsh first connects, not at boot, which keeps it off the battery budget
# on padawan. libvirt-guests stays off too, so guests never autostart and
# are not saved at host shutdown: shut test VMs down before powering off.
{
  virtualisation.libvirtd = {
    enable = true;
    onBoot = "ignore";
    # UEFI with a software TPM 2.0, for Windows 11 and modern Linux guests.
    qemu.swtpm.enable = true;
  };
  systemd.services.libvirtd.wantedBy = lib.mkForce [ ];
  systemd.services.libvirt-guests.wantedBy = lib.mkForce [ ];

  programs.virt-manager.enable = true;

  users.users.${username}.extraGroups = [ "libvirtd" ];
}
