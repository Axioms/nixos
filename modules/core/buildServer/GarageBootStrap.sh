set -euo pipefail # Exit on error, unset variables, and pipe failures

# Wait up to 30 seconds for the garage node ID to become available
for _ in $(seq 1 30); do
  if node_id="$(GARAGEPACKAGE/bin/garage node id 2>/dev/null | cut -d@ -f1)" && [ -n "$node_id" ]; then
    break
  fi
  sleep 1
done

# Fail if the node ID is still not available after the timeout
if [ -z "''${node_id:-}" ]; then
  echo "garage node id did not become available in time" >&2
  exit 1
fi

# If the node has no role assigned, assign it to a zone and update the layout version
if GARAGEPACKAGE/bin/garage status | grep -q 'NO ROLE ASSIGNED'; then
  GARAGEPACKAGE/bin/garage layout assign -z garageZone -c garageCapacity "$node_id"

  # Determine the next layout version
  current_version="$(GARAGEPACKAGE/bin/garage layout show | sed -n 's/^Current cluster layout version: \([0-9][0-9]*\)$/\1/p')"
  if [ -n "$current_version" ]; then
    next_version=$((current_version + 1))
  else
    next_version=1
  fi

  # Apply the new layout version
  GARAGEPACKAGE/bin/garage layout apply --version "$next_version"
fi

# Check if the attic key exists; if not, import it from Sops secrets
#if ! GARAGEPACKAGE/bin/garage key info "$(cat garage_attic_key_id_path)" >/dev/null 2>&1; then
#  GARAGEPACKAGE/bin/garage key import \
#    "$(cat garage_attic_key_id_path)" \
#    "$(cat garage_attic_secret_key_path)" \
#    -n attic \
#    --yes
#fi

# Ensure the 'attic' bucket exists
#if ! GARAGEPACKAGE/bin/garage bucket info attic >/dev/null 2>&1; then
#  GARAGEPACKAGE/bin/garage bucket create attic
#fi

# Grant read, write, and owner permissions on the 'attic' bucket to the imported key
#GARAGEPACKAGE/bin/garage bucket allow \
#  --read \
#  --write \
#  --owner \
#  attic \
#  --key "$(cat garage_attic_key_id_path)"
