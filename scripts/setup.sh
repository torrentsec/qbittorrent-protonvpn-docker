#!/usr/bin/env bash
# One-time setup: creates .env and the folder layout with the right owner.
# Safe to re-run; it never overwrites existing values or files.
set -euo pipefail

cd "$(dirname "$0")/.."

if [[ ! -f .env ]]; then
  cp .env.example .env
  echo "Created .env from .env.example"
fi

# Read a value from .env (last match wins, quotes stripped).
env_get() {
  sed -n "s/^$1=//p" .env | tail -n1 | sed -e 's/^["'\'']//' -e 's/["'\'']$//'
}

# Generate the Gluetun API key if it is still empty.
if [[ -z "$(env_get GSP_GTN_API_KEY)" ]]; then
  key="$(head -c 48 /dev/urandom | base64 | LC_ALL=C tr -dc 'A-Za-z0-9' | cut -c1-32)"
  sed -i.bak "s/^GSP_GTN_API_KEY=.*/GSP_GTN_API_KEY=${key}/" .env && rm -f .env.bak
  echo "Generated GSP_GTN_API_KEY"
fi

config_dir="$(env_get CONFIG_DIR)"; config_dir="${config_dir:-./config}"
data_dir="$(env_get DATA_DIR)";     data_dir="${data_dir:-./data}"
puid="$(env_get PUID)"; puid="${puid:-1000}"
pgid="$(env_get PGID)"; pgid="${pgid:-1000}"

# Layout recommended by the TRaSH guides: torrents and media side by side
# under one root, so the *arr apps can hardlink instead of copying.
dirs=(
  "$config_dir"/{qbittorrent,prowlarr,sonarr,radarr,lidarr,bazarr,jellyfin,seerr}
  "$data_dir"/torrents/{incomplete,tv,movies,music}
  "$data_dir"/media/{tv,movies,music}
)
mkdir -p "${dirs[@]}"

# Docker would create missing folders as root; hand them to PUID:PGID.
if [[ "$(stat -c '%u:%g' "$data_dir" 2>/dev/null || stat -f '%u:%g' "$data_dir")" != "$puid:$pgid" ]]; then
  if [[ $EUID -eq 0 ]]; then
    chown -R "$puid:$pgid" "$config_dir" "$data_dir"
  elif [[ "$(id -u)" == "$puid" ]]; then
    : # already ours
  else
    echo "Note: run 'sudo chown -R $puid:$pgid $config_dir $data_dir' so containers can write there."
  fi
fi

if [[ -z "$(env_get WIREGUARD_PRIVATE_KEY)" ]]; then
  echo
  echo "Next: put your ProtonVPN WireGuard private key in .env (WIREGUARD_PRIVATE_KEY),"
  echo "choose services in COMPOSE_PROFILES, then run: docker compose up -d"
else
  echo
  echo "Ready. Start with: docker compose up -d"
fi
