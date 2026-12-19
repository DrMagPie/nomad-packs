Byparr deployed as job "[[ var "job_name" . ]]" (network_mode=[[ var "network_mode" . ]], port [[ var "port" . ]]).

[[- if eq (var "network_mode" .) "bridge" ]]
Internal:  http://[[ var "job_name" . ]].service.consul:[[ var "port" . ]] (or http://[[ var "job_name" . ]]:[[ var "port" . ]] from Prowlarr)
Discovery: Consul service "[[ var "job_name" . ]]"
[[- else ]]
Web UI:    http://<node-ip>:[[ var "port" . ]]
Discovery: Nomad service "[[ var "job_name" . ]]" (provider=nomad)
[[- end ]]
