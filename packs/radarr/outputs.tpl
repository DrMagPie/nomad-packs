Radarr deployed as job "[[ var "job_name" . ]]" (network_mode=[[ var "network_mode" . ]], port [[ var "port" . ]]).

[[- if eq (var "network_mode" .) "bridge" ]]
Internal:  http://[[ var "job_name" . ]].service.consul:[[ var "port" . ]] (or http://[[ var "job_name" . ]]:[[ var "port" . ]] from sibling bridge packs)
Discovery: Consul service "[[ var "job_name" . ]]" (attach a domain in nomploy for Traefik ingress)
[[- else ]]
Open:      http://<node-ip>:[[ var "port" . ]]
Discovery: Nomad service "[[ var "job_name" . ]]" (provider=nomad)
[[- end ]]
Config:    Docker volume "[[ var "config_volume" . ]]" (/config) — back it up
[[- if ne (var "data_host_path" .) "" ]]
Media:     Host bind "[[ var "data_host_path" . ]]" (/data) — movie library + downloads
[[- else ]]
Media:     Docker volume "[[ var "data_volume" . ]]" (/data) — movie library + downloads
[[- end ]]

Add indexers (connect prowlarr at http://prowlarr:9696), a download client (transmission at http://transmission:9091),
and your root folder under /data/movies. Keep Radarr, the download client, and Jellyfin on the SAME /data volume so
imports use fast hardlinks/atomic moves. Serves plain HTTP — front it with a reverse proxy for TLS.
