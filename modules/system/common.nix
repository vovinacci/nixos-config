{ config, pkgs, username, ... }: {
  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    # root is already trusted by the nixpkgs default; the user is in wheel.
    trusted-users = [ "@wheel" ];
    # numtide's CI builds every nix-ai-tools package against that flake's own
    # locked nixpkgs (flake.nix, no follows), so these store paths match ours.
    # The flake's nixConfig advertises this cache, but a system build ignores
    # flake nixConfig; without it codex compiles locally for ~40 minutes.
    extra-substituters = [ "https://cache.numtide.com" ];
    extra-trusted-public-keys = [ "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g=" ];
  };

  # Flake-only system: nixPath and the registry are pinned to the flake's
  # nixpkgs, so the channel mechanism (and the root channel left over from
  # installation) only adds a second, stale nixpkgs to NIX_PATH.
  nix.channel.enable = false;

  programs.nh = {
    enable = true;
    # Exports NH_FLAKE, so `nh os switch` needs no path argument. `-H darkhero`
    # is also unnecessary - nh defaults the host to the current hostname.
    flake = "/etc/nixos";
    clean.enable = true;
    # Persistent timers: a laptop asleep at Monday 00:00 catches up after it
    # wakes or boots.
    clean.dates = "weekly";
    # Keep >= boot.loader.systemd-boot.configurationLimit (10), or the boot
    # menu gets starved (lanzaboote takes the same limit). See
    # docs/operations.md. The age window keeps two weeks of switches even on
    # a day with many.
    clean.extraArgs = "--keep 10 --keep-since 14d";
  };

  # Store dedup as a weekly job instead of auto-optimise-store, which slows
  # every build. Thursday, so it does not run together with nh clean on the
  # Monday catch-up.
  nix.optimise = {
    automatic = true;
    dates = [ "Thu" ];
  };

  nixpkgs.config.allowUnfree = true;

  # Keep /etc/nixos owned by primary user so rebuilds don't require sudo for editing
  systemd.tmpfiles.rules = [
    "d /etc/nixos 0755 ${username} users -"
  ];

  # Fleet-wide base and rescue tooling. The interactive shell tools (ripgrep,
  # fzf, bat, eza, ...) are workstation concerns, in modules/system/shell.nix.
  programs.git.enable = true;

  programs.neovim = {
    enable        = true;
    defaultEditor = true;   # EDITOR / VISUAL
    viAlias       = true;
    vimAlias      = true;
    # Plugins and language servers come from the user's own config (lazy.nvim +
    # mason), not from the remote-plugin providers.
    withRuby    = false;
    withPython3 = false;
  };

  environment.systemPackages = with pkgs; [
    curl wget
    fd htop btop
    file         # what a file is, by content
    lsof         # what holds a file or port open
    iotop-c      # which process is doing the I/O
    pciutils usbutils
    # Disk health: smartctl for SATA/USB disks, nvme for the NVMe drives.
    smartmontools nvme-cli
    # Partitioning, for the pools on partitions: sgdisk edits the table,
    # partprobe (parted) makes the kernel re-read it without a reboot.
    gptfdisk parted
    # fuser (what holds a mount open before export/umount), killall, pstree.
    psmisc
    # Inspect and repair btrfs filesystems on attached disks; nothing here
    # mounts btrfs, so the module does not pull the tools in by itself.
    btrfs-progs
    # mkfs.vfat and fsck for ESPs and FAT32 sticks.
    dosfstools
    # Windows install images: split install.wim into FAT32-sized parts, inspect,
    # verify.
    wimlib
    # NTFS read-write through FUSE. For writing to a Windows volume, `-o inherit`
    # gives new files the parent folder's permissions, so Windows treats them as
    # its own; the in-kernel ntfs3 driver has no equivalent.
    ntfs3g
    yubikey-manager
    yubikey-personalization
    pcsc-tools
  ];

  programs.nix-ld.enable = true;
  # Added to nix-ld's default set (zlib, openssl, curl, ...) for runtimes that
  # mise and mason download: native Python wheels, Ruby gems, REPLs.
  programs.nix-ld.libraries = with pkgs; [
    libffi
    readline
    ncurses
    sqlite
    libyaml
  ];

  # For programs built outside Nix, such as the runtimes mise downloads: they
  # look for the CA bundle at their build's default path, which NixOS does not
  # have. Programs from nixpkgs find it without this.
  environment.variables.SSL_CERT_FILE = "/etc/ssl/certs/ca-certificates.crt";

  # Virtual CD/DVD drives: vhba module, vhba_ctl udev rule for the cdrom group,
  # D-Bus activated cdemu-daemon user service, and the CLI client.
  programs.cdemu = {
    enable         = true;
    gui            = false;
    image-analyzer = false;
  };

  # Compressed RAM swap, used before the disk swap (priority 5 vs the disk's
  # default negative priority), so the disk swap is only a spill-over.
  zramSwap.enable = true;

  services.fwupd.enable = true;

  # /var/log is persisted (hosts/darkhero/impermanence.nix), so the journal
  # grows without bound - 741 MB accumulated over the first four months. At
  # roughly 170 MB/month, 2G is about a year of retention.
  services.journald.settings.Journal.SystemMaxUse = "2G";

  services.pcscd.enable = true;
  # Restarting pcscd drops every open PC/SC session, which kills an in-flight
  # YubiKey PIV/GPG session mid-rebuild. Leave the running daemon alone on
  # switch; a reboot picks up any new version.
  systemd.services.pcscd.restartIfChanged = false;

  hardware.enableRedistributableFirmware = true;

  services.openssh = {
    enable = true;
    settings.PasswordAuthentication = false;
    # ed25519 only. The default list also has RSA, whose key is not persisted
    # on the tmpfs root and would be regenerated on every boot.
    hostKeys = [
      { type = "ed25519"; path = "/etc/ssh/ssh_host_ed25519_key"; }
    ];
  };

  security.sudo.wheelNeedsPassword = false;
  security.sudo.extraConfig = ''
    Defaults env_keep += "HOME EDITOR VISUAL"
  '';

  programs.zsh.enable = true;
  users.defaultUserShell = pkgs.zsh;

  time.timeZone = "Europe/Kyiv";
  # British English with Ukrainian money, units and paper. No locale combines
  # English words with Ukrainian dates: en_GB time is the closest (dd/mm/yyyy,
  # 24-hour, Monday first). Numbers stay English: a decimal comma breaks scripts.
  # Plasma reads its own copy of these in dotfiles (plasma-localerc).
  i18n.defaultLocale = "en_GB.UTF-8";
  i18n.extraLocaleSettings = {
    LC_MONETARY = "uk_UA.UTF-8";
    LC_MEASUREMENT = "uk_UA.UTF-8";
    LC_PAPER = "uk_UA.UTF-8";
  };
  # Tools and scripts that ask for en_US by name.
  i18n.extraLocales = [ "en_US.UTF-8/UTF-8" ];

  console = {
    useXkbConfig = true;
  };

  services.xserver.xkb = {
    layout  = "us,ua";
    # altgr-intl: accents on right Alt (AltGr+e = e acute), quotes stay plain.
    # Right Alt is AltGr now, so Compose moves to right Ctrl (PrtSc is
    # Plasma's screenshot key) and to Menu on keyboards that have one.
    # Keep in step with dotfiles' sway input block.
    variant = "altgr-intl,";
    options = "grp:ctrl_space_toggle,compose:rctrl,compose:menu";
  };
}
