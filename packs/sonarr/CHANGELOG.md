# Changelog

## 0.2.0

- Default to `bridge` networking (`network_mode` variable: `"bridge"` | `"host"`) with cluster
  `*.service.consul` DNS (`dns_servers`) and Consul service discovery.
- Add optional `data_host_path` variable to bind-mount a host directory at `/data`.

## 0.1.0

- Initial release: Sonarr (TV series PVR) as a host-networked Nomad service with config + shared media volumes,
  PUID/PGID/TZ, and Nomad service discovery.
