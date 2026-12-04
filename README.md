<div align="right">
  <details>
    <summary >🌐 Language</summary>
    <div>
      <div align="center">
        <a href="https://openaitx.github.io/view.html?user=torrentsec&project=qbittorrent-protonvpn-docker&lang=en">English</a>
        | <a href="https://openaitx.github.io/view.html?user=torrentsec&project=qbittorrent-protonvpn-docker&lang=zh-CN">简体中文</a>
        | <a href="https://openaitx.github.io/view.html?user=torrentsec&project=qbittorrent-protonvpn-docker&lang=zh-TW">繁體中文</a>
        | <a href="https://openaitx.github.io/view.html?user=torrentsec&project=qbittorrent-protonvpn-docker&lang=ja">日本語</a>
        | <a href="https://openaitx.github.io/view.html?user=torrentsec&project=qbittorrent-protonvpn-docker&lang=ko">한국어</a>
        | <a href="https://openaitx.github.io/view.html?user=torrentsec&project=qbittorrent-protonvpn-docker&lang=hi">हिन्दी</a>
        | <a href="https://openaitx.github.io/view.html?user=torrentsec&project=qbittorrent-protonvpn-docker&lang=th">ไทย</a>
        | <a href="https://openaitx.github.io/view.html?user=torrentsec&project=qbittorrent-protonvpn-docker&lang=fr">Français</a>
        | <a href="https://openaitx.github.io/view.html?user=torrentsec&project=qbittorrent-protonvpn-docker&lang=de">Deutsch</a>
        | <a href="https://openaitx.github.io/view.html?user=torrentsec&project=qbittorrent-protonvpn-docker&lang=es">Español</a>
        | <a href="https://openaitx.github.io/view.html?user=torrentsec&project=qbittorrent-protonvpn-docker&lang=it">Italiano</a>
        | <a href="https://openaitx.github.io/view.html?user=torrentsec&project=qbittorrent-protonvpn-docker&lang=ru">Русский</a>
        | <a href="https://openaitx.github.io/view.html?user=torrentsec&project=qbittorrent-protonvpn-docker&lang=pt">Português</a>
        | <a href="https://openaitx.github.io/view.html?user=torrentsec&project=qbittorrent-protonvpn-docker&lang=nl">Nederlands</a>
        | <a href="https://openaitx.github.io/view.html?user=torrentsec&project=qbittorrent-protonvpn-docker&lang=pl">Polski</a>
        | <a href="https://openaitx.github.io/view.html?user=torrentsec&project=qbittorrent-protonvpn-docker&lang=ar">العربية</a>
        | <a href="https://openaitx.github.io/view.html?user=torrentsec&project=qbittorrent-protonvpn-docker&lang=fa">فارسی</a>
        | <a href="https://openaitx.github.io/view.html?user=torrentsec&project=qbittorrent-protonvpn-docker&lang=tr">Türkçe</a>
        | <a href="https://openaitx.github.io/view.html?user=torrentsec&project=qbittorrent-protonvpn-docker&lang=vi">Tiếng Việt</a>
        | <a href="https://openaitx.github.io/view.html?user=torrentsec&project=qbittorrent-protonvpn-docker&lang=id">Bahasa Indonesia</a>
        | <a href="https://openaitx.github.io/view.html?user=torrentsec&project=qbittorrent-protonvpn-docker&lang=as">অসমীয়া</a>
      </div>
    </div>
  </details>
</div>

# qBittorrent + ProtonVPN + *arr stack in Docker

> [!WARNING]
> **This repository is no longer maintained.** It is provided as-is and will not
> receive updates, fixes or support. Issues and pull requests may not be
> answered. You're welcome to fork it and adapt it to your needs.

A modular Docker Compose stack:

- **Always on:** qBittorrent, with all of its traffic forced through ProtonVPN
  (WireGuard) by [Gluetun](https://github.com/qdm12/gluetun). The VPN's
  forwarded port is synced into qBittorrent automatically.
- **Optional, turned on in `.env`:** Prowlarr, FlareSolverr, Sonarr, Radarr,
  Lidarr, Bazarr, Jellyfin, Seerr and Watchtower.

## Contents

- [Quick start](#quick-start)
- [Choosing services](#choosing-services)
- [How it fits together](#how-it-fits-together)
- [Wiring the apps together](#wiring-the-apps-together)
- [Configuration reference](#configuration-reference)
- [Everyday commands](#everyday-commands)
- [Troubleshooting](#troubleshooting)
- [Upgrading from older versions](#upgrading-from-older-versions)
- [Repository layout](#repository-layout)

## Quick start

You need Docker with the Compose plugin, v2.24 or newer, and a **paid**
ProtonVPN plan. Port forwarding isn't available on the free plan.

```sh
git clone https://github.com/torrentsec/qbittorrent-protonvpn-docker.git
cd qbittorrent-protonvpn-docker
./scripts/setup.sh
```

`setup.sh` creates `.env`, generates the Gluetun API key, and creates the
`config/` and `data/` folders with the right owner. It never overwrites
anything, so you can re-run it safely.

1. **Get a WireGuard key.** Open
   <https://account.proton.me/u/0/vpn/WireGuard>, enable **NAT-PMP (Port
   Forwarding)**, and create a config for any server. Copy its `PrivateKey`
   into `WIREGUARD_PRIVATE_KEY` in `.env`.
2. **Pick your services.** Set `COMPOSE_PROFILES` in `.env` (see
   [Choosing services](#choosing-services)).
3. **Start the stack:**

   ```sh
   docker compose up -d
   ```

4. **First login to qBittorrent.** Open <http://localhost:8080>. The user is
   `admin`; get the temporary password with
   `docker logs qbittorrent 2>&1 | grep -i password`. Then, under
   **Tools → Options**:
   - **Web UI:** set a permanent password. Then either enable **Bypass
     authentication for clients on localhost**, or put the username and
     password in `QBT_USERNAME` and `QBT_PASSWORD` in `.env`. The port-sync
     mod needs one of the two.
   - **Downloads:** set **Default Save Path** to `/data/torrents`. Enable
     **Keep incomplete torrents in** and set it to
     `/data/torrents/incomplete`.

## Choosing services

Each optional service is a [Compose profile](https://docs.docker.com/compose/how-tos/profiles/).
List the ones you want, comma-separated, in `.env`:

```ini
COMPOSE_PROFILES=prowlarr,flaresolverr,sonarr,radarr,jellyfin,seerr
```

`COMPOSE_PROFILES=all` turns on everything except Watchtower. After changing
the list, run `docker compose up -d --remove-orphans`.

| Profile        | What it does                                       | Web UI |
|----------------|----------------------------------------------------|--------|
| *(always on)*  | **qBittorrent** behind **Gluetun**                 | `:8080` |
| `prowlarr`     | Indexer manager. Feeds every *arr app.             | `:9696` |
| `flaresolverr` | Gets past Cloudflare challenges for some indexers. | internal only |
| `sonarr`       | TV series                                          | `:8989` |
| `radarr`       | Movies                                             | `:7878` |
| `lidarr`       | Music                                              | `:8686` |
| `bazarr`       | Subtitles for Sonarr and Radarr                    | `:6767` |
| `jellyfin`     | Media server                                       | `:8096` |
| `seerr`        | Request portal that sends requests to Sonarr and Radarr | `:5055` |
| `watchtower`   | Nightly automatic image updates. Mounts the Docker socket, so it is opt-in only. | none |

Readarr isn't included because the project has been retired.

## How it fits together

```text
             internet
                ▲
                │ WireGuard tunnel (kill switch)
          ┌─────┴─────┐
          │  gluetun  │◄── qbittorrent (shares gluetun's network)
          └─────┬─────┘
                │ docker network: reach qBittorrent at http://gluetun:8080
  ┌─────────┬───┴─────┬─────────┬─────────┬──────────┬────────┐
prowlarr  sonarr   radarr    lidarr    bazarr   jellyfin   seerr
```

- **Only torrent traffic goes through the VPN.** The other apps use your
  normal connection. To send another service through the VPN, give it
  `network_mode: service:gluetun` and move its `ports:` entry onto `gluetun`.
- **One data folder means instant imports.** Everything follows the
  [TRaSH Guides](https://trash-guides.info/File-and-Folder-Structure/) layout,
  so Sonarr and Radarr hardlink finished downloads into the library instead of
  copying them. Seeding keeps working and no extra disk space is used:

  ```text
  data/
  ├── torrents/{incomplete,tv,movies,music}   ← qBittorrent sees only this part
  └── media/{tv,movies,music}                 ← libraries (Jellyfin: read-only)
  ```

- **Web UIs are private by default.** They're published on `127.0.0.1`. Set
  `BIND_ADDRESS=0.0.0.0` to reach them from other devices on your network.

## Wiring the apps together

Containers reach each other by service name. The one exception is
qBittorrent, which you reach through **`gluetun`**.

| In                  | Add                                    | Address |
|---------------------|----------------------------------------|---------|
| Sonarr/Radarr/Lidarr | Download client → qBittorrent         | Host `gluetun`, port `8080`, category `tv` / `movies` / `music` |
| Sonarr/Radarr/Lidarr | Root folder                           | `/data/media/tv`, `/data/media/movies`, `/data/media/music` |
| Prowlarr            | Settings → Apps → Sonarr, Radarr, …    | `http://sonarr:8989`, `http://radarr:7878`, … (Prowlarr server: `http://prowlarr:9696`) |
| Prowlarr            | Settings → Indexers → FlareSolverr     | `http://flaresolverr:8191`, then tag the indexers that need it |
| Bazarr              | Settings → Sonarr / Radarr             | Host `sonarr` / `radarr` |
| Jellyfin            | Libraries                              | `/data/media/tv`, `/data/media/movies`, `/data/media/music` |
| Seerr               | Jellyfin, Sonarr, Radarr               | `http://jellyfin:8096`, `sonarr`, `radarr` |

Each app's API key is under **Settings → General** in that app.

## Configuration reference

All settings live in `.env`. The full list with comments is in
[`.env.example`](.env.example).

| Variable | Default | Purpose |
|----------|---------|---------|
| `COMPOSE_PROFILES` | *(empty)* | Optional services to run. |
| `WIREGUARD_PRIVATE_KEY` | required | ProtonVPN WireGuard key with NAT-PMP enabled. |
| `SERVER_COUNTRIES` / `SERVER_CITIES` | any | Server filters, comma-separated. |
| `GSP_GTN_API_KEY` | required | Shared secret between Gluetun and the port-sync mod. |
| `QBT_WEBUI_PORT` | `8080` | qBittorrent Web UI port. |
| `QBT_USERNAME` / `QBT_PASSWORD` | *(empty)* | Optional qBittorrent login for the port-sync mod. |
| `PUID` / `PGID` / `UMASK` | `1000` / `1000` / `002` | Owner and permissions of files the containers create. |
| `TZ` | `Etc/UTC` | Timezone, for example `Europe/London`. |
| `BIND_ADDRESS` | `127.0.0.1` | Host address the Web UIs are published on. |
| `CONFIG_DIR` | `./config` | Per-app settings and databases. Back this up. |
| `DATA_DIR` | `./data` | Torrents and media. Must be one filesystem for hardlinks to work. |
| `WATCHTOWER_SCHEDULE` | `0 0 4 * * *` | When Watchtower checks for updates (6-field cron). |

If you leave a required value empty, Compose stops with an error that names
the variable.

## Everyday commands

```sh
docker compose up -d --remove-orphans   # start or apply .env changes
docker compose ps                       # status and health
docker compose logs -f gluetun          # follow one service's logs
docker compose pull && docker compose up -d   # update every image
docker compose down                     # stop (data and config are kept)
```

Check that the VPN is working:

```sh
docker exec qbittorrent curl -s https://ipinfo.io/ip    # should be a ProtonVPN IP, not yours
docker logs gluetun 2>&1 | grep -i "port forwarded"     # the port ProtonVPN forwarded
```

## Troubleshooting

| Symptom | Things to check |
|---------|-----------------|
| `required variable ... is missing a value` | That variable is empty in `.env`. |
| Gluetun keeps restarting or stays unhealthy | Run `docker logs gluetun`. Usually the key is wrong, or no port-forwarding server matches your country or city filter. |
| No forwarded port in Gluetun's logs | The WireGuard config was made without **NAT-PMP**. Generate a new one and update the key. |
| qBittorrent's port never updates | Check the port-sync messages in `docker logs qbittorrent`. A 401 from Gluetun means `GSP_GTN_API_KEY` doesn't match. A qBittorrent auth error means localhost bypass is off and `QBT_USERNAME`/`QBT_PASSWORD` aren't set. |
| Sonarr or Radarr can't reach qBittorrent | Use host `gluetun`, not `qbittorrent`. |
| Imports are copies, not hardlinks | `DATA_DIR` spans more than one filesystem, or an app has a different mount. Use the paths in [Wiring](#wiring-the-apps-together). |
| `Permission denied` on config or data | Run `sudo chown -R $PUID:$PGID config data`, using your values. |
| A Web UI is unreachable from another device | Set `BIND_ADDRESS=0.0.0.0` and run `docker compose up -d`. |

## Upgrading from older versions

1. Stop the old stack from the old checkout: `docker compose down`, or
   `docker-compose down` if you used the old command.
2. `git pull`, then run `./scripts/setup.sh`.
3. Move your existing data into the new layout:
   - qBittorrent settings: `mv qbittorrent config/qbittorrent`
   - Downloads: move them into `data/torrents/`, then update the save paths in
     qBittorrent. If you used `MNT_DOWNLOAD_LOCATION`, set `DATA_DIR` to the
     parent folder instead.
4. Compare your old `.env` with `.env.example`:
   - **Renamed:** `GSP_QBT_USERNAME`/`GSP_QBT_PASSWORD` →
     `QBT_USERNAME`/`QBT_PASSWORD`.
   - **Removed:** `GLUETUN_USER`, `GLUETUN_PASS`, `GSP_QBITTORRENT_PORT`,
     `MNT_DOWNLOAD_LOCATION` and `QBT_DOWNLOAD_LOCATION`.
5. Watchtower is now opt-in. Add `watchtower` to `COMPOSE_PROFILES` if you
   want it.

## Repository layout

```text
compose.yaml          entry point: includes every module
services/_base.yaml   shared defaults (restart, logging, TZ, PUID/PGID, labels)
services/<name>.yaml  one file per service
scripts/setup.sh      one-time setup (.env, API key, folders)
.env.example          every setting, documented
```

To add your own service, create `services/<name>.yaml` that
`extends: { file: services/_base.yaml, service: lsio }` (or `base`), give it a
profile, and add one line to `include:` in `compose.yaml`.

## License

MIT. See [LICENSE](LICENSE).
