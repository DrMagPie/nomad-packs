Transmission deployed as job "[[ var "job_name" . ]]" (network_mode=[[ var "network_mode" . ]], port [[ var "port" . ]], peer port [[ var "peer_port" . ]]).

Internal:  http://[[ var "job_name" . ]].service.consul:[[ var "port" . ]] (or http://[[ var "job_name" . ]]:[[ var "port" . ]] from Sonarr/Radarr)
[[- if eq (var "network_mode" .) "host" ]]
Web UI:    http://<node-ip>:[[ var "port" . ]] (or via Traefik domain)
[[- end ]]
Discovery: Consul service "[[ var "job_name" . ]]"
Config:    Docker volume "[[ var "config_volume" . ]]" (/config; first boot seeds /data/torrents/{complete,incomplete} + uTP/DHT/PEX/LPD/UPnP)
[[- if ne (var "data_host_path" .) "" ]]
Data:      Host bind "[[ var "data_host_path" . ]]" (/data -> /data/torrents/{complete,incomplete})
[[- else ]]
Data:      Docker volume "[[ var "data_volume" . ]]" (/data -> /data/torrents/{complete,incomplete})
[[- end ]]
