{ config, lib, pkgs, ... }:
# Storage layout. Partitions are addressed by GPT partition label and btrfs
# subvolumes by name, so nothing here depends on filesystem UUIDs.
#
#   1 TB NVMe (internal)
#     padawan-esp    2 GiB  vfat   /boot/efi
#     padawan-crypt  rest   LUKS2  btrfs; TPM2 / FIDO2 / recovery key
#       @nix      /nix
#       @persist  /persist   (impermanence.nix)
#       @home     /home
#       @swap     /swap      (swap file, no copy-on-write)
#
# Unlike darkhero there is no ZFS: the whole disk is one LUKS2 volume, so
# /home is encrypted at rest without a separate keystore, and the kernel is
# not tied to ZFS's supported range (see boot.kernelPackages in default.nix).
#
# Creating the layout, from the NixOS installer:
#   sgdisk -Z /dev/nvme0n1
#   sgdisk -n1:0:+2G -t1:ef00 -c1:padawan-esp \
#          -n2:0:0   -t2:8309 -c2:padawan-crypt /dev/nvme0n1
#   mkfs.vfat -F32 -n ESP /dev/disk/by-partlabel/padawan-esp
#   cryptsetup luksFormat --type luks2 /dev/disk/by-partlabel/padawan-crypt
#   cryptsetup open /dev/disk/by-partlabel/padawan-crypt cryptroot
#   mkfs.btrfs -L padawan /dev/mapper/cryptroot
#   mount /dev/mapper/cryptroot /mnt
#   btrfs subvolume create /mnt/@nix /mnt/@persist /mnt/@home /mnt/@swap
#   umount /mnt
# The passphrase given to luksFormat is the recovery key. TPM2 is enrolled
# after the first boot, once Secure Boot is on (PCR 7 changes when it is turned
# on, when keys are enrolled and with every dbx update):
#   systemd-cryptenroll --wipe-slot=tpm2 --tpm2-device=auto --tpm2-pcrs=7 --tpm2-with-pin=yes /dev/disk/by-partlabel/padawan-crypt
#
# PCR 7 with Secure Boot on (hosts/padawan/default.nix) means only a boot chain
# signed with this machine's keys gets the TPM key. The PIN stays as a second
# factor against a stolen laptop; the TPM limits how fast it can be guessed.
{
  # One unlock method only: when crypttab names several, systemd-cryptsetup
  # uses PKCS#11, else FIDO2, else TPM2, never one after another. TPM2 with PIN
  # first; if it fails (PCR 7 changed), the recovery key at the password
  # prompt. The YubiKey FIDO2 slots stay enrolled for a rescue system:
  #   systemd-cryptsetup attach cryptroot /dev/disk/by-partlabel/padawan-crypt - fido2-device=auto
  boot.initrd.systemd.tpm2.enable = true;
  boot.initrd.luks.devices.cryptroot = {
    device = "/dev/disk/by-partlabel/padawan-crypt";
    # TRIM passes through to the SSD. Reveals which blocks are free, which is
    # accepted here for the drive's wear and write speed.
    allowDiscards = true;
    crypttabExtraOpts = [ "tpm2-device=auto" "token-timeout=30s" ];
  };

  services.fstrim.enable = true;
  services.btrfs.autoScrub = {
    enable = true;
    fileSystems = [ "/persist" ];
  };

  # --- filesystems ----------------------------------------------------------
  fileSystems."/" = {
    device  = "none";
    fsType  = "tmpfs";
    options = [ "defaults" "size=4G" "mode=755" ];
  };

  fileSystems."/nix" = {
    device  = "/dev/mapper/cryptroot";
    fsType  = "btrfs";
    options = [ "subvol=@nix" "compress=zstd" "noatime" ];
  };

  fileSystems."/persist" = {
    device  = "/dev/mapper/cryptroot";
    fsType  = "btrfs";
    options = [ "subvol=@persist" "compress=zstd" "noatime" ];
    neededForBoot = true;
  };

  fileSystems."/home" = {
    device  = "/dev/mapper/cryptroot";
    fsType  = "btrfs";
    options = [ "subvol=@home" "compress=zstd" "noatime" ];
  };

  fileSystems."/swap" = {
    device  = "/dev/mapper/cryptroot";
    fsType  = "btrfs";
    options = [ "subvol=@swap" "noatime" ];
  };

  # ESP readable by root only. fmask/dmask=0022 would leave loader/random-seed
  # world-readable (bootctl warns "security hole").
  fileSystems."/boot/efi" = {
    device  = "/dev/disk/by-partlabel/padawan-esp";
    fsType  = "vfat";
    options = [ "fmask=0077" "dmask=0077" ];
  };

  # Spill-over behind zram (common.nix). Inside the LUKS volume, so pages of
  # /home that land here stay encrypted at rest. NixOS creates the file on
  # first boot.
  swapDevices = [{
    device = "/swap/swapfile";
    size   = 16 * 1024;
  }];
}
