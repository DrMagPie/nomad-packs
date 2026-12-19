# Changelog

## 0.2.0

- Default to `bridge` networking (`network_mode` variable: `"bridge"` | `"host"`) with cluster
  `*.service.consul` DNS (`dns_servers`) and Consul service discovery.

## 0.1.0

- Initial release: Jellyseerr as a single host-networked Nomad service with a config volume,
  configurable port and log level, and Nomad service discovery.
