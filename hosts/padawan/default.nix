{ config, lib, pkgs, ... }: {
  imports = [
    ./hardware-configuration.nix
    ./disks.nix
    ./impermanence.nix
    ./vm.nix
  ];

  networking.hostName = "padawan";

  boot.loader = {
    efi = {
      canTouchEfiVariables = true;
      efiSysMountPoint = "/boot/efi";
    };
    systemd-boot = {
      enable = true;
      # /boot/efi is 2 GiB, as on darkhero; 10 generations fit with room to
      # spare. Keep programs.nh.clean's --keep (modules/system/common.nix) >=
      # this.
      configurationLimit = 10;
      # The boot menu editor accepts kernel parameters such as init=/bin/sh,
      # which would give a root shell on a disk the TPM has already unlocked.
      editor = false;
    };
  };

  # Latest kernel: the Ryzen AI 400 (Gorgon Point) CPU and its iGPU are 2026
  # silicon, and amdgpu, amd-pstate and suspend fixes land in new kernels
  # first. Possible here because this host has no ZFS; the only out-of-tree
  # module is vhba (programs.cdemu in common.nix), which follows new kernels
  # quickly.
  boot.kernelPackages = pkgs.linuxPackages_latest;

  # Render a panic as a QR code of the kernel log, as on darkhero.
  boot.kernelParams = [ "drm.panic_screen=qr_code" ];

  # Secure Boot key management (create-keys, enroll-keys, verify); the keys
  # live in /var/lib/sbctl (impermanence.nix).
  environment.systemPackages = [ pkgs.sbctl ];

  # Goodix 27c6:6594 fingerprint reader (libfprint driver goodixmoc). fprintd
  # turns on fprintAuth for every PAM service: sudo and polkit accept a finger
  # or the password, and Plasma's lock screen gets its own kde-fingerprint
  # service. Disk unlock does not use it: a reader only reports a match and
  # holds no secret LUKS could use.
  services.fprintd.enable = true;
  # Logins stay password-only: gnome-keyring unlocks with the login password,
  # so a finger login would leave the keyring locked. Since 26.11 the greetd
  # PAM service only runs the login stack (auth substack login), so the
  # setting belongs on login; it covers tuigreet and the bare TTY.
  security.pam.services.login.fprintAuth = false;

  sops = {
    defaultSopsFile = ../../secrets/secrets.sops.yaml;
    # SSH key bind mount from impermanence happens after neededForUsers secrets run.
    # Use a dedicated age key on /persist (mounted in stage-1, always available).
    age.sshKeyPaths = [];
    age.keyFile = "/persist/var/lib/sops-nix/key.txt";
    age.generateKey = false;
  };

  system.stateVersion = "26.05";
}
