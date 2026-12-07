{ pkgs, ... }:
# ai-update: the one way the AI coding CLIs change version. They come only
# from the nix-ai-tools flake input (dev.nix), whose launchers disable the
# tools' own self-updaters, so a new version arrives only when this command
# moves the input's lock, the new system is switched to, and the change is
# committed. Run it as the user that owns the flake checkout.
#
#   ai-update            update nix-ai-tools, show the version changes, switch, commit
#   ai-update --check    only show what an update would bring; changes nothing
let
  aiUpdate = pkgs.writeShellApplication {
    name = "ai-update";
    runtimeInputs = with pkgs; [ git nix nh jq coreutils ];
    text = ''
      flake=''${NIXOS_FLAKE:-/etc/nixos}
      host=$(hostname -s)
      check=false
      case "''${1:-}" in
        --check) check=true ;;
        "") ;;
        *) echo "usage: ai-update [--check]" >&2; exit 2 ;;
      esac

      cd "$flake"
      if ! git diff --quiet -- flake.lock || ! git diff --cached --quiet -- flake.lock; then
        echo "ai-update: flake.lock in $flake has uncommitted changes; commit or revert them first" >&2
        exit 1
      fi

      versions() {
        # The single-quoted text is a Nix expression, not shell.
        # shellcheck disable=SC2016
        nix eval --json ".#nixosConfigurations.$host.pkgs.ai-tools" --apply '
          t: builtins.listToAttrs (map (n: { name = n; value = t.''${n}.version or "?"; })
            [ "claude-code" "codex" "cursor-agent" "gemini-cli" "antigravity-cli" ])'
      }

      before=$(versions)
      nix flake update nix-ai-tools
      after=$(versions)

      # shellcheck disable=SC2016  # jq program
      changes=$(jq -rn --argjson a "$before" --argjson b "$after" '
        $a | keys[] as $k | select($a[$k] != $b[$k]) | "\($k) \($a[$k]) -> \($b[$k])"')

      if [ -z "$changes" ]; then
        echo "ai-update: no new versions"
        git checkout -- flake.lock
        exit 0
      fi
      echo "$changes"

      if $check; then
        git checkout -- flake.lock
        exit 0
      fi

      # nh shows the package diff and asks before activating. Declining, or a
      # failed build, leaves the system and flake.lock as they were.
      if ! nh os switch "$flake" -H "$host" --ask; then
        git checkout -- flake.lock
        echo "ai-update: not switched; flake.lock restored" >&2
        exit 1
      fi

      git commit -m "chore(flake): Update nix-ai-tools

      $changes" -- flake.lock
    '';
  };
in
{
  environment.systemPackages = [ aiUpdate ];
}
