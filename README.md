# NixOS configuration

[简体中文](README.zh-CN.md)

A personal NixOS Flake for a Niri and Noctalia desktop. It is a reference for readers who want to reuse desktop and development modules across machines while keeping hardware and networking settings local to each host.

**Verified hosts.** `nixos-utm` runs on Apple Silicon macOS in UTM (`aarch64-linux`). Flake discovery, dry activation, system activation, SSH, and HTTPS through the Mac Clash Verge proxy were verified. `nixos-vmware` runs on Windows in VMware (`x86_64-linux`). Boot, Niri, HTTPS through the Windows Clash Verge proxy after reboot, and bidirectional plain-text clipboard sharing through Clipway were verified.

## Read the configuration

| Path | What it owns |
| --- | --- |
| [`flake.nix`](flake.nix) and [`flake.lock`](flake.lock) | Host registration, pinned inputs, and Noctalia Cachix settings |
| [`lib/mksystem.nix`](lib/mksystem.nix) | Assembles a NixOS system from its architecture and machine module and passes the flake inputs to the modules |
| [`machines/nixos-vmware/default.nix`](machines/nixos-vmware/default.nix) | The VMware hostname, proxy, and guest integration |
| [`machines/nixos-utm/default.nix`](machines/nixos-utm/default.nix) | The UTM hostname and module imports |
| [`machines/nixos-utm/hardware-configuration.nix`](machines/nixos-utm/hardware-configuration.nix) and [`machines/nixos-utm/proxy.nix`](machines/nixos-utm/proxy.nix) | The UTM guest's disks, hardware profile, and proxy |
| [`configuration.nix`](configuration.nix) and [`modules/default.nix`](modules/default.nix) | Shared system policy and module entry point |
| [`modules/desktop/`](modules/desktop/), [`modules/dev/`](modules/dev/), and [`modules/networking/`](modules/networking/) | Desktop and input method, development tools, and NetworkManager |
| [`modules/noctalia.nix`](modules/noctalia.nix) and [`modules/virtualization/utm.nix`](modules/virtualization/utm.nix) | Noctalia and UTM guest integration, including the Niri-session clipboard bridge |

## Adapt it to your machine

1. Start from an existing NixOS installation. Use the hardware configuration generated on your own machine and review its boot settings before deploying. The checked-in UTM file contains the original guest's disk UUIDs.
2. Review the user and SSH settings in `configuration.nix`. The current configuration enables password-based SSH. Keep your installed system's `system.stateVersion` when adapting this repository to it.
3. Review the host's proxy import. The UTM profile points to `http://192.168.64.1:7897`, the author's macOS Clash Verge endpoint. Replace it with an endpoint reachable from your guest, or omit the proxy module if your host does not need one.
4. Add any new Nix files to Git before evaluating a Git-backed Flake.

## Validate and deploy

Run these commands on the NixOS guest. They assume the configuration is checked out at `/etc/nixos` and you are using the `nixos-utm` output. For a new host, substitute its output name.

```bash
sudo -E nix flake show /etc/nixos
sudo -EH nixos-rebuild dry-activate --flake /etc/nixos#nixos-utm
```

The first command lists `nixosConfigurations.nixos-utm`. The second builds the system and previews activation. After reviewing the preview, apply the configuration with:

```bash
sudo -EH nixos-rebuild switch --flake /etc/nixos#nixos-utm
```

On the UTM host, the Niri user session starts `clipferry` to bridge Wayland and X11. SPICE handles the clipboard exchange with macOS.

After switching a remote guest, open a fresh SSH connection. If the host uses a proxy, test an HTTPS request from inside the guest.

Both NixOS hosts include Zed through the shared development modules. Its settings and keymap are deployed with chezmoi from the [dotfiles repository](https://github.com/Orangex-position0/dotfiles).

Press `Ctrl+Space` in Niri to open Vicinae after applying the Niri configuration from chezmoi.

Both NixOS hosts install the official ChatGPT Desktop app from Nixpkgs. Open ChatGPT from the application launcher and sign in.

## Maintenance checks

Run the check from the repository root with GNU Make available.

```bash
make check
```

The target runs `nix flake check --no-build` and evaluates the `nixos-utm` system derivation. For VMware, run `make check NIXOS_HOST=nixos-vmware`. GitHub Actions evaluates both hosts on runners that match their architectures. Use `sudo -E make check` if you are working in a root-owned `/etc/nixos` checkout.

If GNU Make is missing on the VM, run `sudo -E nix shell --no-write-lock-file --inputs-from . nixpkgs#gnumake -c make check` from `/etc/nixos` to use the pinned Nixpkgs tool temporarily.

The check leaves the lock file and running system as they are. Use the activation preview above when you also need to build the system and review activation changes.

See the [VM maintenance guide (Chinese)](docs/vm-maintenance.md) for onboarding, post-switch checks, rollback, and UTM troubleshooting.

## Add a host

Create `machines/<name>/default.nix` and import the shared `configuration.nix`, the new guest's hardware file, and any host-specific virtualization or proxy modules. Register the host under `nixosConfigurations` in `flake.nix` using `mkNixosSystem`. Set `system` to the guest architecture and `machineModule` to its machine directory. Keep guest-specific settings in that host's imports.

For changes to the repository, see [AGENTS.md](AGENTS.md) for module boundaries and validation steps. Report exposed credentials privately to the maintainer.

## License

Licensed under the [MIT License](LICENSE).
