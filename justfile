# vim: set ft=make :
#
# Commands for NixOS configuration management.
#
update:
	nix flake update

# Check the configuration for errors
check host=shell("hostname"):
	nix flake check .#{{host}}

# Format all nix files
format:
	nix fmt .

# Lint the code (formatting and statix)
lint host=shell("hostname"): format
	statix check

# Build the configuration
build host=shell("hostname"): lint
	nom build .#nixosConfigurations.{{host}}.config.system.build.toplevel --out-link /tmp/nixos-configuration --fallback

# Test the configuration (dry-run)
test host=shell("hostname"): (build host)
	sudo /tmp/nixos-configuration/dry-activate

# Diff the current system with the new configuration
diff host=shell("hostname"): (test host)
	nvd diff /run/current-system /tmp/nixos-configuration

# Apply the configuration to the bootloader
apply host=shell("hostname"): (diff host)
	sudo nixos-rebuild --flake .#{{host}} boot

# Apply the configuration and switch the system
applynow host=shell("hostname"): (diff host)
	sudo nixos-rebuild --flake .#{{host}} switch

# Build and run the VM
vm: (lint)
	rm vm.qcow2 || echo 0
	nixos-rebuild build-vm --flake .#vm && ./result/bin/run-vm-vm

# Sync the local files to the host
copy host=shell("hostname"):
	rsync -ax --delete --rsync-path="sudo rsync" ./ {{host}}:/etc/nixos/
