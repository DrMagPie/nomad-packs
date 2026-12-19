# jellyfin

[Jellyfin](https://jellyfin.org) — the free software media system. Stream your own movies, TV,
music, and photos to any device, with no tracking and no fees.

Single Nomad service (the official `jellyfin/jellyfin` image, runs as root so fresh volumes are
writable). Defaults to `bridge` networking with Consul service discovery, config/cache volumes, a
shared read-only `/data` media mount, and optional VA-API hardware transcoding.

## Deploy

```sh
nomad-pack registry add nomploy https://github.com/Nomploy/nomad-packs
nomad-pack run jellyfin --registry=nomploy
```

## Configure

| Variable | Default | Description |
| --- | --- | --- |
| `port` | `8096` | Web UI port (maps to container port `8096` in bridge mode). |
| `network_mode` | `"bridge"` | Nomad network mode (`"bridge"` with Consul DNS, or `"host"`). |
| `dns_servers` | `["10.10.0.1"]` | Cluster DNS servers used in bridge mode for `*.service.consul`. |
| `config_volume` | `jellyfin_config` | `/config` — config, metadata, database. |
| `cache_volume` | `jellyfin_cache` | `/cache` — transcode/cache. |
| `data_volume` | `media_data` | `/data`, read-only — shared with Sonarr/Radarr/Transmission. |
| `data_host_path` | `""` | Optional absolute host path to bind read-only at `/data` instead of `data_volume`. |
| `enable_vaapi` | `false` | Pass `/dev/dri` into the container for Intel QuickSync / VA-API hardware transcoding. |
| `published_server_url` | `""` | Optional public URL (`JELLYFIN_PublishedServerUrl`). |
| `image` | `jellyfin/jellyfin:latest` | Container image. Pin a tag in production. |
| `resources` | `{ cpu = 2000, memory = 1024 }` | Task resources; raise cpu for software transcoding. |

## Notes

- Jellyfin binds HTTP port `8096` internally. In `bridge` mode, `port` maps cleanly to container port `8096`.
- Add `/data/media` (or `/data/movies`, `/data/tv`) as libraries in Jellyfin's setup wizard.
- Set `enable_vaapi = true` if your host exposes `/dev/dri` (Intel QuickSync / VA-API) and enable VA-API in **Dashboard → Playback → Transcoding**.
- Pin the job to the node holding the volumes with `constraints`.
