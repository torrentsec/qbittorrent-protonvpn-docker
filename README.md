# qBittorrent + ProtonVPN (WireGuard) in Docker

> [!WARNING]
> **This repository is no longer maintained.** It is provided as-is and will not
> receive updates, fixes or support. Issues and pull requests may not be
> answered. You're welcome to fork it and adapt it to your needs.

Run qBittorrent in Docker with all of its traffic routed through ProtonVPN
(WireGuard) by [Gluetun](https://github.com/qdm12/gluetun), with the
VPN-forwarded port synced into qBittorrent automatically.

## Contents

- [How it works](#how-it-works)
- [Prerequisites](#prerequisites)
- [Setup](#setup)
- [Updating](#updating)
- [Verifying the VPN](#verifying-the-vpn)
- [Troubleshooting](#troubleshooting)
- [Upgrading from an older version of this repo](#upgrading-from-an-older-version-of-this-repo)
- [License](#license)

## How it works

| Service       | Role |
|---------------|------|
| `gluetun`     | Connects to ProtonVPN over WireGuard, picks a P2P server that supports port forwarding, and runs a kill-switch firewall. |
| `qbittorrent` | Uses Gluetun's network stack (`network_mode: service:gluetun`), so it has no route to the internet except through the VPN. |
| Port sync     | The [GSP mod](https://github.com/t-anc/GSP-Qbittorent-Gluetun-sync-port-mod) runs inside the qBittorrent container. It reads the forwarded port from Gluetun's control server and sets it as qBittorrent's listening port. |

The Web UI is published on `127.0.0.1:8080` by default, so only the host
machine can reach it.

## Prerequisites

- Docker with the Compose plugin (`docker compose`). Docker Desktop on macOS
  or Windows includes both.
- A paid ProtonVPN plan. Port forwarding is not available on the free plan.

## Setup

### 1. Clone the repository

```sh
git clone https://github.com/torrentsec/qbittorrent-protonvpn-docker.git
cd qbittorrent-protonvpn-docker
cp .env.example .env
```

### 2. Get a WireGuard private key

1. Go to <https://account.proton.me/u/0/vpn/WireGuard>.
2. Under **VPN options**, enable **NAT-PMP (Port Forwarding)**. Without it,
   port forwarding will not work.
3. Create a config for any server. The key works for every server.
4. Copy the `PrivateKey` value into `WIREGUARD_PRIVATE_KEY` in `.env`.

### 3. Create a Gluetun API key

Since v3.40, Gluetun's control server requires authentication. The port-sync
mod needs a key to read the forwarded port:

```sh
docker run --rm ghcr.io/qdm12/gluetun:v3 genkey
```

Put the output in `GSP_GTN_API_KEY` in `.env`. The control server is not
published to the host. Only processes inside the shared network namespace can
reach it.

### 4. Review the rest of `.env`

| Variable | Default | Purpose |
|----------|---------|---------|
| `SERVER_COUNTRIES` / `SERVER_CITIES` | any | Comma-separated server filters. |
| `PUID` / `PGID` | `1000` | Owner of downloaded files. Run `id` on the host to find yours. |
| `TZ` | `Etc/UTC` | Timezone, for example `Europe/London`. |
| `WEBUI_PORT` | `8080` | qBittorrent Web UI port. |
| `WEBUI_BIND` | `127.0.0.1` | Set to `0.0.0.0` to reach the Web UI from other machines on your LAN. |
| `DOWNLOADS_DIR` | `./downloads` | Host folder for completed downloads. |
| `INCOMPLETE_DIR` | `./incomplete` | Host folder for in-progress downloads. |

### 5. Start it

```sh
docker compose up -d
```

qBittorrent only starts once Gluetun reports itself healthy.

### 6. First login and qBittorrent settings

1. Get the temporary admin password from the logs:

   ```sh
   docker logs qbittorrent 2>&1 | grep -i password
   ```

2. Open <http://localhost:8080> and log in as `admin` with that password.
3. Under **Tools → Options → Web UI**:
   - Set a permanent password. Until you do, a new random one is generated on
     every restart.
   - Enable **Bypass authentication for clients on localhost**. The port-sync
     mod needs this to update the listening port. If you would rather not
     enable it, set `GSP_QBT_USERNAME` and `GSP_QBT_PASSWORD` on the
     `qbittorrent` service instead.
4. Under **Tools → Options → Downloads**:
   - Set **Default Save Path** to `/downloads`.
   - Enable **Keep incomplete torrents in** and set it to `/incomplete`.
5. Restart qBittorrent (`docker compose restart qbittorrent`). Within about a
   minute, the port under **Options → Connection** should match the port
   Gluetun logs as forwarded.

## Updating

```sh
docker compose pull
docker compose up -d
```

Gluetun is pinned to the `v3` tag, so updates stay within the v3 major
version.

## Verifying the VPN

```sh
# Public IP seen from inside the tunnel. This should be a ProtonVPN address, not your own.
docker exec qbittorrent curl -s https://ipinfo.io/ip

# The port ProtonVPN forwarded
docker logs gluetun 2>&1 | grep -i "port forwarded"
```

## Troubleshooting

| Symptom | Things to check |
|---------|-----------------|
| `required variable ... is missing a value` | That variable is empty in `.env`. |
| Gluetun keeps restarting or stays unhealthy | Run `docker logs gluetun`. Usually the private key is wrong, or no P2P server matches your country or city filter. Try clearing `SERVER_CITIES`. |
| No forwarded port in Gluetun's logs | The WireGuard config was generated without **NAT-PMP**. Generate a new one with it enabled and update the key. |
| Port never updates in qBittorrent | Check the port-sync messages in `docker logs qbittorrent`. A `401` from Gluetun means the API key doesn't match. A failure talking to qBittorrent means localhost bypass is off (see step 6). |
| Web UI unreachable from another device | Set `WEBUI_BIND=0.0.0.0` and run `docker compose up -d`. |

## Upgrading from an older version of this repo

- **Downloads location changed.** Downloads used to go into the repository
  folder itself, which also put `.env` inside qBittorrent's view. They now go
  to `./downloads`, or `DOWNLOADS_DIR`. Move existing files there and update
  the paths in qBittorrent.
- **Gluetun authentication.** Gluetun 3.40+ rejected the port-sync mod because
  no API key was configured. The compose file now sets one from
  `GSP_GTN_API_KEY`. Generate a real key as described in step 3.
- **Removed variables.** `GLUETUN_USER`, `GLUETUN_PASS` and
  `GSP_QBITTORRENT_PORT` were never used and can be deleted from `.env`.
- **Watchtower removed.** It was configured to update only labelled
  containers, and none were labelled, so it never did anything. It also
  needed access to the Docker socket. Update by hand instead (see
  [Updating](#updating)).
- **Web UI only on localhost by default.** Set `WEBUI_BIND=0.0.0.0` for the
  old behaviour.

To clean up the old Watchtower container:

```sh
docker compose up -d --remove-orphans
```

## License

MIT. See [LICENSE](LICENSE).
