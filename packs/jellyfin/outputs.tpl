Jellyfin deployed as job "[[ var "job_name" . ]]" (network_mode=[[ var "network_mode" . ]], port [[ var "port" . ]]).

[[- if eq (var "network_mode" .) "bridge" ]]
Internal:  http://[[ var "job_name" . ]].service.consul:[[ var "port" . ]] (or http://[[ var "job_name" . ]]:[[ var "port" . ]] from sibling bridge packs)
Discovery: Consul service "[[ var "job_name" . ]]" (attach a domain in nomploy for Traefik ingress)
[[- else ]]
Web UI:    http://<node-ip>:[[ var "port" . ]]
Discovery: Nomad service "[[ var "job_name" . ]]" (provider=nomad)
[[- end ]]

Complete the setup wizard on first visit and create your admin user.

Volumes:
  - [[ var "config_volume" . ]] -> /config  (config, metadata, database)
  - [[ var "cache_volume" . ]]  -> /cache   (transcode/cache)
[[- if ne (var "data_host_path" .) "" ]]
  - [[ var "data_host_path" . ]] -> /data   (host bind, read-only; add /data/media as your library)
[[- else ]]
  - [[ var "data_volume" . ]]   -> /data   (Docker volume, read-only; add /data/media as your library)
[[- end ]]

Set enable_vaapi = true to pass /dev/dri for Intel QuickSync / VA-API hardware transcoding. Pin the job to
the node holding the volumes.
