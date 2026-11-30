{ pkgs, ... }:
# Session components for the wlroots compositors (sway, labwc), which ship no
# panel, launcher, notification daemon or polkit agent of their own. All are
# started from the compositor's config in the user's dotfiles. Plasma brings
# its own equivalents and does not need this module.
{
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
    wl-clipboard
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
