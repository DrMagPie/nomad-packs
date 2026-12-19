# Changelog

## 0.2.0

- Default to `bridge` networking (`network_mode` variable: `"bridge"` | `"host"`) with cluster
  `*.service.consul` DNS (`dns_servers`) and Consul service discovery.
- Standardize shared media mount to `data_volume = "media_data"` mounted read-only at `/data`
  (aligned with `sonarr`/`radarr`/`bazarr`/`lidarr`/`transmission`), plus optional `data_host_path`
  bind mount.
- Add optional `enable_vaapi` boolean variable to pass `/dev/dri` for Intel QuickSync / VA-API
  hardware transcoding.

## 0.1.0

- Initial release: Jellyfin media system as a single host-networked Nomad service with config,
  cache, and read-only media volumes, an optional published server URL, and Nomad service
  discovery.
