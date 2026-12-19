# transmission

[Transmission](https://transmissionbt.com/) — a lightweight, no-nonsense **BitTorrent client** with a clean web UI and
a well-supported RPC API. A great download client for the *arr stack (Sonarr/Radarr/Prowlarr) or standalone.

Single Nomad service with config, shared `/data`, and watch volumes. Defaults to **`host` networking**
(for direct LAN BitTorrent peer reachability, UPnP/NAT-PMP, and LPD) while still registering in
**Consul** so sibling bridge-mode \*arr packs reach it at `http://transmission:9091`.

## Deploy

```sh
nomad-pack registry add nomploy https://github.com/DrMagPie/nomad-packs
nomad-pack run transmission --registry=nomploy
```

## Configure

| Variable | Default | Description |
| --- | --- | --- |
| `port` | `9091` | Web UI / RPC port. |
| `peer_port` | `51413` | BitTorrent peer port (TCP + UDP). |
| `network_mode` | `"host"` | Nomad network mode (`"host"` recommended for UPnP/DHT/LPD/peer port, or `"bridge"`). |
| `dns_servers` | `["10.10.0.1"]` | Cluster DNS servers used in bridge mode for `*.service.consul`. |
| `image` | `lscr.io/linuxserver/transmission:latest` | Container image. Pin a tag in production. |
| `config_volume` | `transmission_config` | `/config` — settings and resume data. |
| `data_volume` | `media_data` | `/data` — shared with Sonarr/Radarr/Jellyfin (`/data/torrents/{complete,incomplete}`). |
| `data_host_path` | `""` | Optional absolute host path to bind at `/data` instead of `data_volume`. |
| `watch_volume` | `transmission_watch` | `/watch` — drop `.torrent` files here to auto-add. |
| `user` / `pass` | `""` / `""` | Optional Web UI / RPC credentials (`USER`/`PASS`). |
| `puid` / `pgid` | `1000` / `1000` | User/group that owns the files (`PUID`/`PGID`). |
| `tz` | `UTC` | Container timezone (`TZ`). |
| `resources` | `{ cpu = 300, memory = 256 }` | Task resources. |

## Notes

- **First-boot `settings.json` seeding:** LinuxServer's `transmission` image ignores
  `TRANSMISSION_DOWNLOAD_DIR` env vars and ships defaults pointing to `/downloads/complete` with
  `utp-enabled: false` and `lpd-enabled: false`. On first boot (when `/config/settings.json` does
  not exist yet), the `init-settings` prestart task creates `/data/torrents/{complete,incomplete}`
  and seeds `/config/settings.json` with `/data/torrents/{complete,incomplete}`, `utp-enabled`,
  `lpd-enabled`, `dht-enabled`, `pex-enabled`, and `port-forwarding-enabled` all set to `true`.
  Existing `/config/settings.json` files are never overwritten.
- **Why `network_mode = "host"` by default:** In Nomad's CNI `bridge` mode, port `51413` binds
  only to the WireGuard overlay (`10.10.0.1`) and UPnP/NAT-PMP multicast cannot reach your LAN
  router. Running Transmission in `host` mode lets UPnP open `51413` TCP/UDP on your router and
  enables DHT/uTP/LPD peer discovery even when a tracker returns HTTP 5xx — while `provider = "consul"`
  keeps `http://transmission:9091` resolving from bridge-mode Sonarr/Radarr.
- **Upgrading an existing deployment** that already created `/config/settings.json` before `0.3.0`:
  update it via Transmission's Web UI (*Preferences → Torrents / Peers*) or via JSON-RPC:
  ```sh
  SID=$(curl -sS -D - -o /dev/null http://127.0.0.1:9091/transmission/rpc | awk 'tolower($1)=="x-transmission-session-id:"{print $2}' | tr -d '\r\n')
  curl -sS http://127.0.0.1:9091/transmission/rpc \
    -H "X-Transmission-Session-Id: $SID" -H "Content-Type: application/json" \
    -d '{"jsonrpc":"2.0","id":1,"method":"session_set","params":{"utp_enabled":true,"lpd_enabled":true,"download_dir":"/data/torrents/complete","incomplete_dir":"/data/torrents/incomplete","incomplete_dir_enabled":true}}'
  ```
- **Pairs with** [prowlarr](../prowlarr), [sonarr](../sonarr), [radarr](../radarr), and
  [jellyfin](../jellyfin) — all share `/data` (`media_data` or `data_host_path`) for instant
  atomic hardlink imports with no Remote Path Mapping. Pin the job to the node holding the volumes
  with `constraints`.
