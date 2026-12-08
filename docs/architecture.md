# Architecture

| Folder     | What lives there                                                                           |
| ---------- | ------------------------------------------------------------------------------------------ |
| `lib/`     | Nix functions: `mkHost` builds one host, `mkMesh` builds the colmena hive and nixosConfigurations |
| `blocks/`  | Building blocks (NixOS modules). All of them are imported into every host, each is off until enabled |
| `hosts/`   | One folder per NixOS host, plus `others.nix` for devices without a config here (phones, linc-n2, …) |
| `mesh/`    | Relationships between hosts: which host runs, stores or backs up what                        |
| `private/` | git-crypt encrypted data (ips, domains, keys, syncthing ids)                                 |
| `secrets/` | sops encrypted secrets, one file per host                                                    |

## Hosts

Every directory in `hosts/` is a host. It needs:

- `meta.nix` - plain data about the host (`user`, `ip`, `interface`, `graphics`, `tags`, `sync-id`, …) and its colmena `deployment`.
  It must not depend on any NixOS config, so other hosts and the mesh can read it.
- `configuration.nix` - which profiles and blocks are enabled, boot, hardware, state version.

Inside modules the facts of the current host are available as `config.marci.host.*` (typed options, see `blocks/host.nix`).
The facts of *all* devices are available as the `hosts` module argument (used by the mesh).

## Blocks and namespaces

| Folder                  | Option namespace          |
| ----------------------- | ------------------------- |
| `blocks/profiles`       | `marci.profiles.*` (common, baremetal, server, gui, mobile, vm) |
| `blocks/configurations` | `marci.configurations.*`  |
| `blocks/desktops`       | `marci.desktops.*`        |
| `blocks/programs`       | `marci.programs.*`        |
| `blocks/services`       | `marci.services.*`        |

New blocks have to be added to the `default.nix` of their folder. Every option they define must be guarded by `mkIf cfg.enable`,
since every block is evaluated on every host.

## Mesh

`mesh/` is imported into every host. It enables services with node lists (e.g. `immich.nodes.service = [ "inspirion" ]`),
and each service block checks `config.marci.host.name` to decide which part to run on the current host.
`marci.mesh.enable = false` takes a host out of the mesh.

`mesh/access.nix` sets the `admins` and which devices may log in as which user (`marci`, `colmena`) on the servers
(every host running sshd). Admins can also decrypt every sops file: `.sops.yaml` is generated from the `age-key` of
every host and the admins with `nix run .#sops-config`, which also re-keys `secrets/`. Never edit `.sops.yaml` by hand.

Changing the mesh usually touches several hosts - deploy all of them together, e.g. `colmena apply --on @homelab,@vps`.

## Outputs

- `colmena apply` - regular deployment (`colmenaHive`).
- `nixosConfigurations.<host>` - the exact same configuration as the colmena node, used for the first
  installation with nixos-anywhere.
- `nix run .#add-host` - add and install a new host (`scripts/add-host.sh`).
- `nix run .#sops-config` - write `.sops.yaml` and re-key `secrets/` (`scripts/sops-config.sh`).

## Adding a host

1. Create `hosts/<name>/` with `meta.nix` (incl. `public-key`, `age-key` and `sync-id` from `private/`),
   `configuration.nix` (importing `./hardware-configuration.nix` and `./disks.nix`) and `disks.nix`
   with `/dev/disk/by-id/xxx` as the disk.
2. Boot the target into the NixOS installer and run, on an admin machine:
   ```sh
   nix run .#add-host -- [--admin] <name> <installer-ip> [syncthing-role|none]
   ```
   It generates the hardware config, asks for the disk, creates the ssh, age and syncthing keys, registers them in
   `private/`, `mesh/` and `secrets/`, regenerates `.sops.yaml`, builds and installs with nixos-anywhere and sets the
   user password. Every step can be re-run.
3. Commit, deploy the other hosts (syncthing devices, ssh keys) and run `sudo tailscale up` on the new host.
