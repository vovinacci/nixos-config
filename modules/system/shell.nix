{ pkgs, ... }: {
  # Interactive shell and terminal tooling. Binaries only: shell init (zsh
  # plugins, atuin/zoxide/fzf hooks), git, tmux and yazi configuration live in
  # the user's dotfiles, so the programs.{atuin,zoxide,fzf,bat} NixOS modules -
  # which inject system-wide shell init - are deliberately not used.
  environment.systemPackages = with pkgs; [
    # zsh plugins. Data, not configuration: nothing here is loaded unless
    # ~/.zshrc sources it. Installing them systemwide gives the user's
    # dotfiles a stable path to source (/run/current-system/sw/share/...)
    # instead of a /nix/store path that breaks at the next garbage collection.
    # oh-my-zsh is not here: dotfiles clones it into ~/.local/share/oh-my-zsh,
    # so `omz update` can update it in place.
    zsh-powerlevel10k
    zsh-fzf-tab
    zsh-autosuggestions
    zsh-syntax-highlighting
    zsh-history-substring-search

    ripgrep
    fzf
    zoxide
    atuin
    eza
    bat
    bat-extras.batman
    delta        # git pager
    difftastic   # structural diff, on demand
    tmux
    fastfetch    # config in dotfiles, ~/.config/fastfetch/config.jsonc

    # Plain package, not programs.yazi: that module always passes a settings
    # submodule ({ yazi = {}; theme = {}; ... }), which fails the wrapper's
    # `settings == { }` test, so yazi gets YAZI_CONFIG_HOME pointing at an
    # empty store directory and ignores ~/.config/yazi. pkgs.yazi with default
    # arguments sets no YAZI_CONFIG_HOME and still carries its optional deps
    # (fd, rg, fzf, zoxide, poppler, 7zz, ffmpeg, resvg, chafa) on its PATH.
    yazi

    # yazi previewer / action plugin runtime deps
    mediainfo
    glow
    ouch
    trash-cli    # restore.yazi reads the freedesktop trash through it
  ];

  # The system profile links only the directories in environment.pathsToLink.
  # `/share/zsh` is there by default (so powerlevel10k, zsh-autosuggestions and
  # zsh-history-substring-search arrive under share/zsh/{themes,plugins}), but
  # these two install to a directory of their own and would be dropped from
  # the profile without being listed here - the package is in the closure, yet
  # nothing appears under /run/current-system/sw/share.
  environment.pathsToLink = [
    "/share/fzf-tab"
    "/share/zsh-syntax-highlighting"
  ];

  # gpg-agent is the SSH agent (YubiKey): user sockets for gpg-agent and its
  # ssh emulation, SSH_AUTH_SOCK, and pinentry-program in /etc/gnupg.
  programs.gnupg.agent = {
    enable           = true;
    enableSSHSupport = true;
    pinentryPackage  = pkgs.pinentry-qt;
  };

  # Route gpg through pcscd (services.pcscd in common.nix). scdaemon's built-in
  # CCID driver claims the YubiKey's USB interface exclusively, which leaves
  # pcscd with "No reader found" and breaks ykman piv and age-plugin-yubikey.
  environment.etc."gnupg/scdaemon.conf".text = ''
    disable-ccid
  '';

  # `,` runs any nixpkgs binary without installing it.
  programs.nix-index-database.comma.enable = true;
}
