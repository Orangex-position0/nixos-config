# NixOS repository instructions

## Locate the change

- Start at `flake.nix` for host registration and `machines/<name>/default.nix` for that host's imports. `nixos-utm` is the verified `aarch64-linux` deployment.
- Keep hostnames, hardware profiles, and proxy endpoints under `machines/<name>/`. Import guest integrations from the corresponding host entry. Keep shared system settings in `configuration.nix` and reusable feature modules under `modules/`.
- Read `README.md` for deployment and host onboarding. When a change affects a documented command or capability, update `README.md` and `README.zh-CN.md` together.

## Edit and verify

1. Run `git status --short` before editing. Preserve existing staged and unstaged work and keep the diff scoped to the request.
2. Preserve disk UUIDs, boot settings, user definitions, `system.stateVersion`, and `flake.lock` unless the task calls for changing them. Keep secrets out of tracked files. Stage new Nix files referenced by the Flake before evaluation.
3. For Nix changes, run the relevant checks on the target guest. Verify a documentation-only change with link and diff checks.

   ```bash
   sudo -E nix flake show /etc/nixos
   sudo -EH nixos-rebuild dry-activate --flake /etc/nixos#nixos-utm
   ```

4. Run `nixos-rebuild switch` only after the user explicitly authorizes activation. For a remote activation, verify a fresh SSH login and test HTTPS through the proxy when configured. Report any checks that remain pending.
