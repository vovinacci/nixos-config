{ pkgs, ... }:
# Session components for sway, which ships no panel, launcher, notification
# daemon, Bluetooth UI or polkit agent of its own. All are started from the
# sway config and the sway-session.target user units in the user's dotfiles.
# Plasma brings its own equivalents (bluedevil, plasma-nm, polkit-kde-agent,
# Klipper, Night Light, Spectacle) and does not need this module.
{
  # blueman's D-Bus mechanism and blueman-manager (waybar's Bluetooth
  # on-click). The package's XDG autostart entry for blueman-applet carries no
  # OnlyShowIn, so on a host that also offers Plasma it started a second
  # Bluetooth tray next to bluedevil. The overlay drops that entry; sway does
  # not run XDG autostart, and the dotfiles start blueman-applet with
  # sway-session.target instead.
  services.blueman.enable = true;
  nixpkgs.overlays = [
    (_final: prev: {
      blueman = prev.blueman.overrideAttrs (old: {
        postInstall = (old.postInstall or "") + ''
          rm -f $out/etc/xdg/autostart/blueman.desktop
        '';
      });
    })
  ];

  # The system profile only links the directories in environment.pathsToLink,
  # and /libexec is not among them. polkit-gnome's authentication agent lives
  # there, so the user's polkit agent unit dies with 203/EXEC without this.
  environment.pathsToLink = [ "/libexec" ];

  environment.systemPackages = with pkgs; [
    grim slurp

    # session components, started from the user's compositor config
    waybar
    swaynotificationcenter
    wofi
    cliphist
    wl-clip-persist
    wlsunset
    udiskie
    networkmanagerapplet
    polkit_gnome   # agent binary is libexec/polkit-gnome-authentication-agent-1
    satty
    wf-recorder
    # Plasma installs its own copy; this one is for hosts without Plasma.
    xdg-user-dirs
  ];
}
