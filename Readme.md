# NixOS Configuration

Personal NixOS flake configuration for several hosts: `johannes-pc`
(Sway/GNOME, gaming, development, local AI, ...), `jroehl-nixos`,
`uta-laptop`, `nixos-vm` and `live-usb`.

## Apply

    sudo nixos-rebuild switch --flake .#<host>

The available host names are defined in `flake.nix` under
`nixosConfigurations`.

## Structure

- `flake.nix` — entry point, defines `nixosConfigurations`.
- `hosts/<name>/` — host-specific configuration (hardware, filesystems,
  hostname, `hostSpecifics` values, ...). Every host also imports the
  root-level modules.
- Remaining `*.nix` files at the root — topical, host-independent modules
  (desktop, gaming, editor, maintenance, ...). `host-specific-options.nix`
  defines the `hostSpecifics` options with which hosts enable or disable
  host-dependent behaviour.
- `pkgs/` — custom package definitions, either as a single `pkgs/<name>.nix`
  or as `pkgs/<name>/package.nix` with sibling files.
- `AGENTS.md` — rules for coding agents; `CLAUDE.md` refers to it.

Details about individual modules (what's enabled, which options are set) live
in the respective file rather than here, so this overview doesn't go stale.
