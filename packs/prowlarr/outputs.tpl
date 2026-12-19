Prowlarr deployed as job "[[ var "job_name" . ]]" (network_mode=[[ var "network_mode" . ]], port [[ var "port" . ]]).

[[- if eq (var "network_mode" .) "bridge" ]]
Internal:  http://[[ var "job_name" . ]].service.consul:[[ var "port" . ]] (or http://[[ var "job_name" . ]]:[[ var "port" . ]] from sibling bridge packs)
Discovery: Consul service "[[ var "job_name" . ]]" (attach a domain in nomploy for Traefik ingress)
[[- else ]]
Open:      http://<node-ip>:[[ var "port" . ]]
Discovery: Nomad service "[[ var "job_name" . ]]" (provider=nomad)
[[- end ]]
Config:    Docker volume "[[ var "config_volume" . ]]" (/config) — back it up

Add your indexers in Prowlarr, then connect your apps (Settings > Apps) so it syncs indexers to the sonarr /
radarr packs automatically (in bridge mode, use http://sonarr:8989, http://radarr:7878, and http://prowlarr:9696).
Serves plain HTTP — front it with a reverse proxy for TLS. Only use indexers you're entitled to.
