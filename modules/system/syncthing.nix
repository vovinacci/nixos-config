{ username, ... }: {
  # Syncthing for the user's synced folders. Devices and folders are paired in
  # the GUI (http://127.0.0.1:8384), not declared here: device IDs and the
  # untrusted peer's address stay out of this public repository. With both
  # override options off, the NixOS service leaves that GUI state alone.
  services.syncthing = {
    enable = true;
    user = username;
    group = "users";
    dataDir = "/home/${username}";
    # Keys and the device database go to state, not ~/.config, which dotfiles
    # manages.
    configDir = "/home/${username}/.local/state/syncthing";
    overrideDevices = false;
    overrideFolders = false;
    # Dials out only: the always-on peer accepts the connections.
    openDefaultPorts = false;
  };
}
