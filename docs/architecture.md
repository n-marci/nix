# Architecture

| Folder     | What lives there                                                                           |
| ---------- | ------------------------------------------------------------------------------------------ |
| `lib/`     | Nix functions: `mkHost` builds one host, `mkMesh` builds the colmena hive and install configs |
| `blocks/`  | Building blocks (NixOS modules). All of them are imported into every host, each is off until enabled |
| `hosts/`   | One folder per NixOS host, plus `devices.nix` for devices without a config here (phones, linc-n2, …) |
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
| `blocks/profiles`       | `marci.profiles.*` (common, baremetal, server, gui, mobile, vm, install) |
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

Changing the mesh usually touches several hosts - deploy all of them together, e.g. `colmena apply --on @homelab,@vps`.

## Outputs

- `colmena apply` - regular deployment (`colmenaHive`).
- `nixosConfigurations.<host>` - the same host with the `install` profile on top: no mesh (the sops age key
  isn't on the machine yet), but ssh, the colmena user and tailscale, so it can be deployed with colmena afterwards.
  Services configured directly in the host (not via the mesh) that need sops secrets will fail until the key is copied.

## Adding a host

1. `hosts/<name>/meta.nix`, `configuration.nix`, `hardware-configuration.nix` (and `disks.nix` for disko).
2. `secrets/<name>.yaml` + a rule in `.sops.yaml`.
3. `git add` the new files - flakes only see tracked files.
