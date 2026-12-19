# transmission

[Transmission](https://transmissionbt.com/) — a lightweight, no-nonsense **BitTorrent client** with a clean web UI and
a well-supported RPC API. A great download client for the *arr stack (Sonarr/Radarr/Prowlarr) or standalone.

Single Nomad service with config, shared `/data`, and watch volumes (defaults to `bridge` networking with Consul service discovery).

## Deploy

```sh
nomad-pack registry add nomploy https://github.com/Nomploy/nomad-packs
nomad-pack run transmission --registry=nomploy
```

## Configure

| Variable | Default | Description |
| --- | --- | --- |
| `port` | `9091` | Web UI / RPC port. |
| `peer_port` | `51413` | BitTorrent peer port (TCP + UDP). Forward it on your router for good connectivity. |
| `network_mode` | `"bridge"` | Nomad network mode (`"bridge"` with Consul DNS, or `"host"`). |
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

> **Pairs with** [prowlarr](https://packs.nomploy.com/packs/prowlarr),
> [sonarr](https://packs.nomploy.com/packs/sonarr), [radarr](https://packs.nomploy.com/packs/radarr) and
> [jellyfin](https://packs.nomploy.com/packs/jellyfin) — all share `/data` (`media_data`) out of the box
> for instant atomic hardlink imports with no Remote Path Mapping. In bridge mode, connect from Sonarr/Radarr
> using host `transmission` and port `9091`. Pin the job to the node holding the volumes with `constraints`.
