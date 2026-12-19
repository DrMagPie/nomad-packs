# Changelog

## 0.2.0

- Default to `bridge` networking (`network_mode` variable: `"bridge"` | `"host"`) with cluster
  `*.service.consul` DNS (`dns_servers`) and Consul service discovery.

## 0.1.0

- Initial release: Prowlarr (indexer manager for the *arr stack) as a host-networked Nomad service with a
  persistent /config volume, PUID/PGID/TZ, and Nomad service discovery.
