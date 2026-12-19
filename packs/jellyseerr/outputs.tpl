Jellyseerr deployed as job "[[ var "job_name" . ]]" (network_mode=[[ var "network_mode" . ]], port [[ var "port" . ]]).

[[- if eq (var "network_mode" .) "bridge" ]]
Internal:  http://[[ var "job_name" . ]].service.consul:[[ var "port" . ]] (or http://[[ var "job_name" . ]]:[[ var "port" . ]] from sibling bridge packs)
Discovery: Consul service "[[ var "job_name" . ]]" (attach a domain in nomploy for Traefik ingress)
[[- else ]]
Web UI:    http://<node-ip>:[[ var "port" . ]]
Discovery: Nomad service "[[ var "job_name" . ]]" (provider=nomad)
[[- end ]]

On first visit, sign in with your Jellyfin/Plex account and connect your media server plus
Sonarr/Radarr (in bridge mode: http://jellyfin:8096, http://sonarr:8989, http://radarr:7878).
Config and the SQLite database live on the [[ var "data_volume" . ]] volume
(/app/config) — pin the job to that node with the constraints variable. Pairs with the jellyfin pack.
