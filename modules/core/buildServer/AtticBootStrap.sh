set -euo pipefail # Exit on error, unset variables, and pipe failures

# Define a root directory for bootstrap state and export environment variables
state_root=/var/lib/attic-bootstrap
export HOME="$state_root"
export XDG_CONFIG_HOME="$state_root/xdg"

# Prepare the XDG configuration directory
rm -rf "$XDG_CONFIG_HOME"
mkdir -p "$XDG_CONFIG_HOME"

# Generate a bootstrap token with wide permissions for 10 years
token=$(/run/current-system/sw/bin/atticd-atticadm make-token \
  --sub bootstrap \
  --validity '10 years' \
  --pull '*' \
  --push '*' \
  --delete '*' \
  --create-cache '*' \
  --configure-cache '*' \
  --configure-cache-retention '*' \
  --destroy-cache '*')

# Log into the local Attic instance using the newly created token
ATTICCLIENT login bootstrap http://127.0.0.1:8080/ "$token"

# Ensure a specific bootstrap cache exists and is public
if ! ATTICCLIENT cache info bootstrap:atticBootstrapCache >/dev/null 2>&1; then
  ATTICCLIENT cache create bootstrap:atticBootstrapCache --public
fi

# Configure the cache as public
ATTICCLIENT cache configure bootstrap:atticBootstrapCache --public
# Save the cache information to a local file for persistence
ATTICCLIENT cache info bootstrap:atticBootstrapCache > "$state_root/atticBootstrapCache.info"
