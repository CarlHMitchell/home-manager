# Deploying NixOS to Raspberry Pis with deploy-rs

Build on an x86_64 machine, copy the closure to the target over SSH, activate it, and
roll back automatically if the target can't confirm the new generation.

## Deploy without activation

export NIXPKGS_ALLOW_UNFREE=1; nix run .#deploy-rs -- .#rpi-4b-mediaplayer --boot -- --impure

## How it's wired

| Piece | Location |
| --- | --- |
| deploy-rs flake input, `.#deploy-rs` CLI package | `modules/nix/tools/deploy-rs [N]/flake-parts.nix` |
| `flake.deploy.nodes` option, `lib.mkDeployNode` helper | `modules/nix/tools/deploy-rs [N]/deploy-rs.nix` |
| One node per target | `modules/hosts/<host>/deploy.nix` |
| QEMU/binfmt so x86_64 can build aarch64 | `modules/system/settings/aarch64-emulation [NS]/` |

Defaults from `mkDeployNode`: SSH as `carl`, activate as `root` via passwordless sudo,
host = the NixOS config name (Tailscale MagicDNS), `remoteBuild = false`.

## Adding another Pi (e.g. a Pi 5)

1. Create the host under `modules/hosts/rpi-5-<name>/` with `flake-parts.nix` calling
   `mkNixos "aarch64-linux" "<name>"`. It needs the `ssh` module, your authorized keys,
   and `security.sudo.wheelNeedsPassword = false` (as the 4B does).
2. Add `modules/hosts/rpi-5-<name>/deploy.nix`:

   ```nix
   {inputs, ...}: {
     flake.deploy.nodes = inputs.self.lib.mkDeployNode "aarch64-linux" "<name>" {};
   }
   ```

   Pass overrides in the last argument, e.g. `{hostname = "192.168.1.50";}`.

## One-time setup

- **Update the flake** after adding/changing inputs:
  ```sh
  nix run .#write-flake
  nix flake lock
  ```
- **Binfmt on this machine.**
  - NixOS (`carl-nixos`): import `aarch64-emulation`; `nixos-rebuild switch` applies it.
  - Ubuntu ThinkPad:
    1. `sudo apt install qemu-user-static binfmt-support`
    2. Check `cat /proc/sys/fs/binfmt_misc/qemu-aarch64` shows `enabled` with flags `F`.
    3. Rebuild and activate system-manager (`mise run update`, or the command in
       `modules/nix/tools/system-manager [S]/system-manager.nix`). This replaces
       `/etc/nix/nix.conf` with a generated one that adds
       `extra-platforms = aarch64-linux`. Confirm with
       `nix config show | grep extra-platforms`.
- **Target must already run this config.** Flash the SD image once
  (`nix build .#nixosConfigurations.rpi-4b-mediaplayer.config.system.build.sdImage`),
  boot it and join Tailscale. After that, use deploy-rs.
- **Trust the host key**: `ssh carl@rpi-4b-mediaplayer` once.

## Deploy

```sh
# Deploy one host (this repo's `.#deploy-rs` = the CLI pinned in flake.lock, the same
# input that generates the activation scripts, so CLI and activation always match)
nix run .#deploy-rs -- .#rpi-4b-mediaplayer --skip-checks

# Unpinned CLI from GitHub; works, but its version may drift from the activation scripts
nix run github:serokell/deploy-rs -- .#rpi-4b-mediaplayer --skip-checks

# Deploy every node
nix run .#deploy-rs -- . --skip-checks

# Build and push without activating
nix run .#deploy-rs -- .#rpi-4b-mediaplayer --skip-checks --dry-activate
```

`--skip-checks` is needed because deploy-rs's flake checks would try to build for the
declared `systems` (x86_64 only).

The first build runs under QEMU for anything not in cache.nixos.org and is slow; later
deploys reuse the store.

## Troubleshooting

- `a 'aarch64-linux' with features {} is required to build ...`: the Nix daemon doesn't
  list `aarch64-linux` in `extra-platforms`, or binfmt isn't registered.
- Permission/trust errors on copy: your SSH user must be in the Pi's `trusted-users`
  (`@wheel` is by default).
- Activation rolled back: the Pi didn't confirm within the timeout. Check
  `journalctl -u deploy-rs-canary` and network access on the Pi, then retry.
- To skip magic rollback: add `--magic-rollback false`.
- Avoid QEMU builds by setting `remoteBuild = true` (Pi builds itself; slow) or by using
  a native aarch64 builder.
