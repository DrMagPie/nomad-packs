# seerr

[Seerr](https://docs.seerr.dev) — the unified successor to Jellyseerr and Overseerr for **media
discovery and request management** with Jellyfin, Plex, and Emby. Users browse and request movies
and TV; Seerr integrates with Sonarr and Radarr to fulfil requests automatically.

Single Nomad service with a persistent `/app/config` volume (and a `prestart` ownership init task
for Seerr's non-root `UID 1000` user). Defaults to `bridge` networking with Consul service
discovery. Pairs with the [jellyfin](../jellyfin), [sonarr](../sonarr), and [radarr](../radarr)
packs.

## Deploy

```sh
nomad-pack registry add nomploy https://github.com/DrMagPie/nomad-packs
nomad-pack run seerr --registry=nomploy
```

## Configure

| Variable | Default | Description |
| --- | --- | --- |
| `port` | `5055` | Web UI port (`PORT`). |
| `network_mode` | `"bridge"` | Nomad network mode (`"bridge"` with Consul DNS, or `"host"`). |
| `dns_servers` | `["10.10.0.1"]` | Cluster DNS servers used in bridge mode for `*.service.consul`. |
| `log_level` | `info` | `LOG_LEVEL` — debug/info/warn/error. |
| `tz` | `UTC` | Container timezone (`TZ`). |
| `config_volume` | `seerr_config` | `/app/config` — settings + SQLite database (set to `jellyseerr_config` to migrate from Jellyseerr). |
| `image` | `ghcr.io/seerr-team/seerr:latest` | Container image. Pin a tag in production. |
| `resources` | `{ cpu = 500, memory = 512 }` | Task resources. |

Sign in with your Jellyfin/Plex/Emby account on first visit and connect Jellyfin
(`http://jellyfin:8096`) + Sonarr (`http://sonarr:8989`) + Radarr (`http://radarr:7878`). Pin the
job to the node holding the volume with `constraints`.
