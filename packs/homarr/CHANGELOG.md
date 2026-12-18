# Changelog

## 0.2.0

- Default to `bridge` networking (`network_mode` variable: `"bridge"` | `"host"`) with cluster
  `*.service.consul` DNS (`dns_servers`) and Consul service discovery, avoiding internal port 3000
  collisions with nomploy.

## 0.1.0

- Initial release: Homarr (self-hosted homelab dashboard with live app integrations) as a host-networked Nomad
  service with a persistent /appdata volume, SECRET_ENCRYPTION_KEY, configurable port, and Nomad service
  discovery.
