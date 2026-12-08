{ username, ... }: {
  # User-mode xremap sets up uinput and adds the user to the input and uinput
  # groups itself.
  services.xremap = {
    enable      = true;
    serviceMode = "user";    # user session so it can reach WAYLAND_DISPLAY for app detection
    userName    = username;
    # The window-tracking backends (withWlroots, withKDE) come from the
    # desktop profiles: sway.nix and plasma.nix.
    watch       = true;      # also grab keyboards plugged in after login
    # exact_match: without it xremap still matches when extra modifiers are
    # held, so Super+Shift+C/V left as Ctrl+Shift+C/V and sway's $mod+Shift+c
    # (reload) and $mod+Shift+v (clipboard history) never fired.
    # Alt sits where Cmd is on a Mac keyboard, so Alt+key does what Cmd+key
    # does there; Super+C/V/X stay as well. Left alone (exact_match): Alt+1..9
    # and Shift+Alt+V (Plasma: desktops, clipboard history; dotfiles), and
    # zsh's fzf cd on Alt+Shift+C. The terminal gets only copy, paste, cut and
    # select all: zsh keeps every other Alt key (word moves, Alt+.), and
    # Ghostty's own Alt+[ ] and Alt+Shift+[ ] (splits, tabs; dotfiles).
    # Cost: Alt+letter no longer opens menus (F10 does).
    config.keymap = [
      {
        name = "terminals";
        exact_match = true;
        application.only = [ "com.mitchellh.ghostty" ];
        remap = {
          "SUPER-c" = "C-Shift-c"; "SUPER-v" = "C-Shift-v"; "SUPER-x" = "C-Shift-x";
          "Alt-c"   = "C-Shift-c"; "Alt-v"   = "C-Shift-v"; "Alt-x"   = "C-Shift-x";
          "Alt-a"   = "C-Shift-a";
        };
      }
      # Browsers: Alt+[ ] go back and forward, as Cmd+[ ] on a Mac (Firefox's
      # own Alt+Left/Right). Alt+Left/Right do nothing here: Home/End through
      # xremap misfired in Firefox (history jumps), and its own back/forward
      # is not wanted on those keys.
      {
        name = "browsers";
        exact_match = true;
        application.only = [ "firefox" ];
        remap = {
          "Alt-leftbrace" = "Alt-left"; "Alt-rightbrace" = "Alt-right";
          "Alt-left" = [ ]; "Alt-right" = [ ];
        };
      }
      {
        name = "macos-style keys";
        exact_match = true;
        application.not = [ "com.mitchellh.ghostty" ];
        remap = {
          "SUPER-c" = "C-c"; "SUPER-v" = "C-v"; "SUPER-x" = "C-x";
          # Editing
          "Alt-c" = "C-c"; "Alt-v" = "C-v"; "Alt-x" = "C-x"; "Alt-a" = "C-a";
          "Alt-z" = "C-z"; "Alt-Shift-z" = "C-Shift-z";
          "Alt-s" = "C-s"; "Alt-f" = "C-f";
          # Tabs and windows
          "Alt-t" = "C-t"; "Alt-Shift-t" = "C-Shift-t"; "Alt-w" = "C-w";
          "Alt-n" = "C-n"; "Alt-l" = "C-l"; "Alt-r" = "C-r"; "Alt-q" = "C-q";
          # Previous/next tab, as Cmd+Shift+[ ] on a Mac (Ghostty binds its own)
          "Alt-Shift-leftbrace" = "C-pageup"; "Alt-Shift-rightbrace" = "C-pagedown";
          # Text navigation
          "Alt-left" = "home"; "Alt-right" = "end"; "Alt-backspace" = "C-backspace";
        };
      }
    ];
  };
}
