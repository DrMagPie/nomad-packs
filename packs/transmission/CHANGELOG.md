# Changelog

## 0.2.0

- Default to `bridge` networking (`network_mode` variable: `"bridge"` | `"host"`) with cluster
  `*.service.consul` DNS (`dns_servers`) and Consul service discovery.
- Standardize volumes to `config_volume` (`/config`) and shared `data_volume = "media_data"`
  (`/data`) with optional `data_host_path` bind mount and TRaSH-compatible download paths
  (`/data/torrents/complete`, `/data/torrents/incomplete`).
- Add optional Web UI / RPC `user` and `pass` variables.

## 0.1.0

- Initial release: Transmission as a single host-networked Nomad service.
