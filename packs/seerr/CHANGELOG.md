# Changelog

## 0.1.0

- Initial release: Seerr (official successor to Jellyseerr/Overseerr) using
  `ghcr.io/seerr-team/seerr:latest`, `init = true`, `prestart` UID `1000:1000` volume ownership
  init, configurable `network_mode` (default `"bridge"` with `*.service.consul` DNS and Consul
  service discovery), and persistent `/app/config` volume.
