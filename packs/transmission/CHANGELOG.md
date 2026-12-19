# Changelog

## 0.3.0

- Default `network_mode` to `"host"` (still overridable to `"bridge"`) while keeping
  `provider = "consul"` so BitTorrent UPnP/NAT-PMP, LPD, and peer port `51413` work directly on
  the LAN interface while sibling bridge packs still resolve `http://transmission:9091`.
- Add `prestart` `init-settings` task to create `/data/torrents/{complete,incomplete}` and seed
  `/config/settings.json` on first boot (fixing LinuxServer's image ignoring
  `TRANSMISSION_DOWNLOAD_DIR` and defaulting `utp-enabled`/`lpd-enabled` to `false`).

## 0.2.0

- Default to `bridge` networking (`network_mode` variable: `"bridge"` | `"host"`) with cluster
  `*.service.consul` DNS (`dns_servers`) and Consul service discovery.
- Standardize volumes to `config_volume` (`/config`) and shared `data_volume = "media_data"`
  (`/data`) with optional `data_host_path` bind mount and TRaSH-compatible download paths
  (`/data/torrents/complete`, `/data/torrents/incomplete`).
- Add optional Web UI / RPC `user` and `pass` variables.

## 0.1.0

- Initial release: Transmission as a single host-networked Nomad service.
