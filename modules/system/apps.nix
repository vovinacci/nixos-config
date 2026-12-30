{ pkgs, ... }: {
  environment.systemPackages = with pkgs; [
    zip
    unzip
    p7zip
    playerctl
    pavucontrol
    slack
    signal-desktop
    telegram-desktop
    # WhatsApp. Not karere: its nixpkgs build (3.x) loses the session on every
    # restart, and upstream supports only its Flathub build.
    zapzap
    zoom-us
    teams-for-linux
    vscode
    intellij-idea
    remmina
    bitwarden-desktop
    bitwarden-cli
  ];
}
