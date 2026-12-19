Transmission deployed as job "[[ var "job_name" . ]]" (network_mode=[[ var "network_mode" . ]], port [[ var "port" . ]]).

[[- if eq (var "network_mode" .) "bridge" ]]
Internal:  http://[[ var "job_name" . ]].service.consul:[[ var "port" . ]] (or http://[[ var "job_name" . ]]:[[ var "port" . ]] from sibling bridge packs)
Discovery: Consul service "[[ var "job_name" . ]]" (attach a domain in nomploy for Traefik ingress)
[[- else ]]
Web UI:    http://<node-ip>:[[ var "port" . ]]
Discovery: Nomad service "[[ var "job_name" . ]]" (provider=nomad)
[[- end ]]
Config:    Docker volume "[[ var "config_volume" . ]]" (/config)
[[- if ne (var "data_host_path" .) "" ]]
Data:      Host bind "[[ var "data_host_path" . ]]" (/data -> /data/torrents/{complete,incomplete})
[[- else ]]
Data:      Docker volume "[[ var "data_volume" . ]]" (/data -> /data/torrents/{complete,incomplete})
[[- end ]]
