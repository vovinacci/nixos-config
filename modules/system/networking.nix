{ config, pkgs, ... }: {
  networking = {
    networkmanager.enable = true;
    # Port 22 is opened by services.openssh.openFirewall (default true).
    firewall.enable = true;
    # WireGuard tunnels are NetworkManager connections (built in, no plugin):
    #   nmcli connection import type wireguard file <name>.conf
    # A tunnel that routes everything sends replies back through wg, which
    # the strict reverse-path check drops; loose keeps the anti-spoofing
    # check for addresses that have no route at all.
    firewall.checkReversePath = "loose";
  };

  # wg(8) for inspecting tunnels (wg show) and generating keys (wg genkey).
  environment.systemPackages = [ pkgs.wireguard-tools ];

  # Keybase and its FUSE file system (KBFS, mounted at ~/keybase) as user
  # services. services.keybase installs the keybase package.
  services.keybase.enable = true;
  services.kbfs.enable = true;

  # Live capture as the user: setcap dumpcap wrapper for the wireshark group
  # (the user is added in profiles/workstation.nix). GUI build, not the default
  # wireshark-cli.
  programs.wireshark = {
    enable  = true;
    package = pkgs.wireshark;
  };
}
