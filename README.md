# NixOS Fleet Configuration

Flake-based NixOS configuration for the `darkhero` workstation and the `padawan`
laptop. Manages the system
configuration declaratively with ephemeral root and SOPS-encrypted secrets. User
configuration (dotfiles) is not managed here - it lives in the user's own dotfiles
repository; this repo installs the software those dotfiles configure.

## Repository Layout

```
flake.nix        - inputs, host definitions, mkSystem helper
flake.lock       - locked dependency versions
hosts/           - per-host hardware, boot, and impermanence config
modules/system/  - NixOS modules (hardware, services, system and user packages)
pkgs/            - packages not in nixpkgs, called from the module that uses them
profiles/        - module collections wired together per use-case
secrets/         - SOPS-encrypted secrets (*.sops.yaml)
docs/            - operational documentation
```

## Hosts

| Host     | Role                | Architecture  |
|----------|---------------------|---------------|
| darkhero | Primary workstation | x86\_64-linux |
| padawan  | Laptop (ThinkPad T14 Gen 7 AMD) | x86\_64-linux |

## Architecture Notes

- **Ephemeral root**: `/` is a tmpfs (size in each host's `disks.nix`). Only `/nix`, `/home`, and `/persist` survive
  reboots. On darkhero they are ZFS datasets on `rpool`, with `/home` encrypted (see
  `hosts/darkhero/disks.nix`); on padawan they are btrfs subvolumes inside one LUKS2
  volume (see `hosts/padawan/disks.nix`). System state listed in each host's
  `impermanence.nix` is bind-mounted from `/persist`.
- **Secrets**: SOPS/age with a three-key model - host age key (boot-time), user age key
  (session), and YubiKey (interactive editing). See [Security](docs/security.md).
- **Nixpkgs channel**: the stable release named in `flake.nix` (`inputs.nixpkgs.url`).

## Quick Start

Rebuild and switch (`nh` wraps `nixos-rebuild` and handles privilege elevation
itself, so no `sudo`):

```shell
nh os switch
```

`programs.nh.flake` exports `NH_FLAKE=/etc/nixos`, so no path argument is needed,
and nh defaults the host to the current hostname. Add `-u` when you also want to
bump every flake input. Build without activating:

```shell
nh os build
```

Test in a VM before switching:

```shell
nh os build-vm
./result/bin/run-darkhero-vm
```

## Further Reading

- [Agent Instructions](AGENTS.md) - how automated agents must work in this repo
- [Contributing](CONTRIBUTING.md) - making changes, testing, commit conventions
- [Cheat Sheet](docs/cheatsheet.md) - everyday commands
- [Operations](docs/operations.md) - updates, rollbacks, adding hosts, test VMs
- [Security](docs/security.md) - secrets management, YubiKey, key rotation
- [Storage](docs/storage.md) - disks, ZFS pools, encryption and the unlock chain, recovery
