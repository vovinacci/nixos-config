{ username, ... }:
let
  home = "/home/${username}";
in {
  # Daily restic backup of the user's documents to S3-compatible storage.
  # Repository, password and the storage key come from files dotfiles renders
  # from Bitwarden; none of them is in this repository. The first run creates
  # the repository. Check it with: restic-home snapshots
  services.restic.backups.home = {
    user = username;
    repositoryFile = "${home}/.config/restic/repository";
    passwordFile = "${home}/.config/restic/password";
    paths = [ "${home}/Documents" ];
    initialize = true;
    # The laptop sleeps most nights: Persistent catches up on the next wake,
    # and the inhibitor keeps a running backup from being cut by suspend.
    timerConfig = {
      OnCalendar = "daily";
      Persistent = true;
      RandomizedDelaySec = "1h";
    };
    inhibitsSleep = true;
    pruneOpts = [
      "--keep-daily 7"
      "--keep-weekly 5"
      "--keep-monthly 12"
    ];
  };

  # inhibitsSleep runs systemd-inhibit as the user, outside any session; logind
  # asks polkit, which would want interactive authentication. Allow exactly
  # this action for this user.
  security.polkit.extraConfig = ''
    polkit.addRule(function(action, subject) {
      if (action.id == "org.freedesktop.login1.inhibit-block-sleep" &&
          subject.user == "${username}") {
        return polkit.Result.YES;
      }
    });
  '';

  # Storage key: profile "contabo" in the user's ~/.aws/credentials.
  systemd.services.restic-backups-home.environment = {
    AWS_SHARED_CREDENTIALS_FILE = "${home}/.aws/credentials";
    AWS_PROFILE = "contabo";
  };
}
