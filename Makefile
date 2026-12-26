NIXOS_HOST ?= nixos-utm

.PHONY: check
check:
	nix flake check --no-build --no-write-lock-file .
	nix eval --no-write-lock-file --raw ".#nixosConfigurations.$(NIXOS_HOST).config.system.build.toplevel.drvPath"
	@printf '\n'
